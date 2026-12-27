import 'dart:convert';

import 'package:drift/drift.dart';

/// The area-scoped field records of the shared child register, the campaigns
/// (M7) and the pregnancy journey (M6). Retains the server payload and its sync
/// metadata inside the same encrypted SQLite database as the household record.
class FieldRecordStore {
  const FieldRecordStore(this._db);

  static const String tableName = 'child_field_records';
  static const String children = 'children';
  static const String visits = 'campaign_household_status';
  static const String campaignDoses = 'campaign_child_doses';
  static const String routineDoses = 'immunisations';
  static const String ancContacts = 'anc_schedule';
  static const String ttDoses = 'tt_doses';
  static const String supplementLogs = 'supplement_logs';
  static const String healthDocuments = 'health_documents';
  static const String outcomes = 'pregnancy_outcomes';

  /// Parents before children: a baby belongs to its outcome.
  static const List<String> tables = [
    ancContacts, ttDoses, supplementLogs, healthDocuments, outcomes, //
    children, visits, campaignDoses, routineDoses,
  ];

  final GeneratedDatabase _db;

  Future<void> create() async {
    await _db.customStatement("""
      CREATE TABLE IF NOT EXISTS $tableName (
        local_order INTEGER PRIMARY KEY AUTOINCREMENT,
        entity_table TEXT NOT NULL,
        id TEXT NOT NULL,
        area_id TEXT,
        created_on_device INTEGER NOT NULL,
        server_seq INTEGER,
        version INTEGER,
        conflict_id TEXT,
        deleted INTEGER NOT NULL CHECK (deleted IN (0, 1)),
        data TEXT NOT NULL CHECK (json_valid(data)),
        household_id TEXT GENERATED ALWAYS AS (json_extract(data, '\$.householdId')) VIRTUAL,
        pregnancy_id TEXT GENERATED ALWAYS AS (json_extract(data, '\$.pregnancyId')) VIRTUAL,
        campaign_id TEXT GENERATED ALWAYS AS (json_extract(data, '\$.campaignId')) VIRTUAL,
        record_day TEXT GENERATED ALWAYS AS (
          coalesce(json_extract(data, '\$.visitedOn'), json_extract(data, '\$.givenOn'))
        ) VIRTUAL,
        UNIQUE (entity_table, id)
      )
    """);
    await _db.customStatement(
      'CREATE INDEX IF NOT EXISTS child_field_records_area ON $tableName (entity_table, area_id, deleted)',
    );
    await _db.customStatement(
      'CREATE INDEX IF NOT EXISTS child_field_records_household '
      'ON $tableName (entity_table, area_id, household_id, campaign_id, deleted)',
    );
    await _db.customStatement(
      'CREATE INDEX IF NOT EXISTS child_field_records_pregnancy ON $tableName (entity_table, pregnancy_id, deleted)',
    );
  }

  /// Version 9: the table took only the child and campaign records before.
  Future<void> upgrade() async {
    const old = '${tableName}_v8';
    await _db.customStatement('ALTER TABLE $tableName RENAME TO $old');
    await _db.customStatement('DROP INDEX IF EXISTS child_field_records_area');
    await _db.customStatement('DROP INDEX IF EXISTS child_field_records_household');
    await create();
    const columns = 'local_order, entity_table, id, area_id, created_on_device, server_seq, version, conflict_id, deleted, data';
    await _db.customStatement('INSERT INTO $tableName ($columns) SELECT $columns FROM $old');
    await _db.customStatement('DROP TABLE $old');
  }

  Future<void> save({
    required String table,
    required String id,
    required String? areaId,
    required DateTime createdOnDevice,
    required Map<String, Object?> data,
    bool deleted = false,
    int? serverSeq,
    int? version,
  }) =>
      _db.customStatement(
        '''
        INSERT INTO $tableName (entity_table, id, area_id, created_on_device, server_seq, version, deleted, data)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT (entity_table, id) DO UPDATE SET
          area_id = excluded.area_id, created_on_device = excluded.created_on_device,
          server_seq = excluded.server_seq, version = excluded.version, conflict_id = NULL,
          deleted = excluded.deleted, data = excluded.data
        ''',
        [table, id, areaId, createdOnDevice.millisecondsSinceEpoch, serverSeq, version, deleted ? 1 : 0, jsonEncode(data)],
      );

  Future<List<ChildFieldRecord>> records(
    String table, {
    required String areaId,
    String? householdId,
    String? campaignId,
    String? through,
  }) async {
    final rows = await _db.customSelect(
      '''
      SELECT id, data FROM $tableName
      WHERE entity_table = ? AND area_id = ? AND deleted = 0
        ${householdId == null ? '' : 'AND household_id = ?'}
        ${campaignId == null ? '' : 'AND campaign_id = ?'}
        ${through == null ? '' : 'AND record_day <= ?'}
      ORDER BY record_day DESC, server_seq IS NULL DESC, server_seq DESC, local_order DESC
      ''',
      variables: [
        Variable.withString(table),
        Variable.withString(areaId),
        if (householdId != null) Variable.withString(householdId),
        if (campaignId != null) Variable.withString(campaignId),
        if (through != null) Variable.withString(through),
      ],
    ).get();

    return [
      for (final row in rows)
        ChildFieldRecord(row.read<String>('id'), jsonDecode(row.read<String>('data')) as Map<String, dynamic>),
    ];
  }

  /// The records of these pregnancies, or of every pregnancy in the area, in
  /// the server's order and then in the order they were saved here (LI-7).
  Future<List<ChildFieldRecord>> journey(String table, {String? areaId, Iterable<String>? pregnancyIds}) async {
    final rows = await _db.customSelect(
      '''
      SELECT id, data, area_id, created_on_device FROM $tableName
      WHERE entity_table = ? AND deleted = 0
        ${areaId == null ? '' : 'AND area_id = ?'}
        ${pregnancyIds == null ? '' : 'AND pregnancy_id IN (SELECT value FROM json_each(?))'}
      ORDER BY server_seq IS NULL, server_seq, local_order
      ''',
      variables: [
        Variable.withString(table),
        if (areaId != null) Variable.withString(areaId),
        if (pregnancyIds != null) Variable.withString(jsonEncode(pregnancyIds.toList())),
      ],
    ).get();
    return [for (final row in rows) _record(row)];
  }

  Future<ChildFieldRecord?> byId(String table, String id) async {
    final row = await _db.customSelect(
      'SELECT id, data, area_id, created_on_device FROM $tableName WHERE entity_table = ? AND id = ? AND deleted = 0',
      variables: [Variable.withString(table), Variable.withString(id)],
    ).getSingleOrNull();
    return row == null ? null : _record(row);
  }

  static ChildFieldRecord _record(QueryRow row) => ChildFieldRecord(
        row.read<String>('id'),
        jsonDecode(row.read<String>('data')) as Map<String, dynamic>,
        areaId: row.read<String?>('area_id'),
        createdOnDevice: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_on_device'), isUtc: true),
      );

  /// Edits a stored record, keeping its server number and version.
  Future<void> edit(String table, String id, Map<String, Object?> data, {bool deleted = false}) => _db.customStatement(
        'UPDATE $tableName SET data = ?, deleted = ? WHERE entity_table = ? AND id = ?',
        [jsonEncode(data), deleted ? 1 : 0, table, id],
      );

  Future<void> clear({required bool keepQueued}) => _db.customStatement(
        'DELETE FROM $tableName'
        '${keepQueued ? ' WHERE NOT EXISTS (SELECT 1 FROM outbox WHERE outbox.entity_table = $tableName.entity_table AND outbox.record_id = $tableName.id)' : ''}',
      );
}

class ChildFieldRecord {
  const ChildFieldRecord(this.id, this.data, {this.areaId, this.createdOnDevice});

  final String id;
  final Map<String, dynamic> data;
  final String? areaId;
  final DateTime? createdOnDevice;
}
