// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HouseholdsTable extends Households
    with TableInfo<$HouseholdsTable, LocalHousehold> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HouseholdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _householdNumberMeta = const VerificationMeta(
    'householdNumber',
  );
  @override
  late final GeneratedColumn<String> householdNumber = GeneratedColumn<String>(
    'household_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _villageMeta = const VerificationMeta(
    'village',
  );
  @override
  late final GeneratedColumn<String> village = GeneratedColumn<String>(
    'village',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    householdNumber,
    address,
    village,
    latitude,
    longitude,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    areaId,
    createdBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'households';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalHousehold> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('household_number')) {
      context.handle(
        _householdNumberMeta,
        householdNumber.isAcceptableOrUnknown(
          data['household_number']!,
          _householdNumberMeta,
        ),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('village')) {
      context.handle(
        _villageMeta,
        village.isAcceptableOrUnknown(data['village']!, _villageMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalHousehold map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalHousehold(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      householdNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_number'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      village: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}village'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
    );
  }

  @override
  $HouseholdsTable createAlias(String alias) {
    return $HouseholdsTable(attachedDatabase, alias);
  }
}

class LocalHousehold extends DataClass implements Insertable<LocalHousehold> {
  final String id;
  final int? serverSeq;
  final String? householdNumber;
  final String? address;
  final String? village;
  final double? latitude;
  final double? longitude;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;
  final String? areaId;
  final String? createdBy;
  const LocalHousehold({
    required this.id,
    this.serverSeq,
    this.householdNumber,
    this.address,
    this.village,
    this.latitude,
    this.longitude,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    this.areaId,
    this.createdBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || householdNumber != null) {
      map['household_number'] = Variable<String>(householdNumber);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || village != null) {
      map['village'] = Variable<String>(village);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    return map;
  }

  HouseholdsCompanion toCompanion(bool nullToAbsent) {
    return HouseholdsCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      householdNumber: householdNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(householdNumber),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      village: village == null && nullToAbsent
          ? const Value.absent()
          : Value(village),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
    );
  }

  factory LocalHousehold.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalHousehold(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      householdNumber: serializer.fromJson<String?>(json['householdNumber']),
      address: serializer.fromJson<String?>(json['address']),
      village: serializer.fromJson<String?>(json['village']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'householdNumber': serializer.toJson<String?>(householdNumber),
      'address': serializer.toJson<String?>(address),
      'village': serializer.toJson<String?>(village),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
    };
  }

  LocalHousehold copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> householdNumber = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<String?> village = const Value.absent(),
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
  }) => LocalHousehold(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    householdNumber: householdNumber.present
        ? householdNumber.value
        : this.householdNumber,
    address: address.present ? address.value : this.address,
    village: village.present ? village.value : this.village,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
  );
  LocalHousehold copyWithCompanion(HouseholdsCompanion data) {
    return LocalHousehold(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      householdNumber: data.householdNumber.present
          ? data.householdNumber.value
          : this.householdNumber,
      address: data.address.present ? data.address.value : this.address,
      village: data.village.present ? data.village.value : this.village,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalHousehold(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('householdNumber: $householdNumber, ')
          ..write('address: $address, ')
          ..write('village: $village, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    householdNumber,
    address,
    village,
    latitude,
    longitude,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    areaId,
    createdBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalHousehold &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.householdNumber == this.householdNumber &&
          other.address == this.address &&
          other.village == this.village &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy);
}

class HouseholdsCompanion extends UpdateCompanion<LocalHousehold> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> householdNumber;
  final Value<String?> address;
  final Value<String?> village;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<int> rowid;
  const HouseholdsCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.householdNumber = const Value.absent(),
    this.address = const Value.absent(),
    this.village = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HouseholdsCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.householdNumber = const Value.absent(),
    this.address = const Value.absent(),
    this.village = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice);
  static Insertable<LocalHousehold> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? householdNumber,
    Expression<String>? address,
    Expression<String>? village,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (householdNumber != null) 'household_number': householdNumber,
      if (address != null) 'address': address,
      if (village != null) 'village': village,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HouseholdsCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? householdNumber,
    Value<String?>? address,
    Value<String?>? village,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<int>? rowid,
  }) {
    return HouseholdsCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      householdNumber: householdNumber ?? this.householdNumber,
      address: address ?? this.address,
      village: village ?? this.village,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (householdNumber.present) {
      map['household_number'] = Variable<String>(householdNumber.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (village.present) {
      map['village'] = Variable<String>(village.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HouseholdsCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('householdNumber: $householdNumber, ')
          ..write('address: $address, ')
          ..write('village: $village, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WomenTable extends Women with TableInfo<$WomenTable, LocalWoman> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WomenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patientCodeMeta = const VerificationMeta(
    'patientCode',
  );
  @override
  late final GeneratedColumn<String> patientCode = GeneratedColumn<String>(
    'patient_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _husbandNameMeta = const VerificationMeta(
    'husbandName',
  );
  @override
  late final GeneratedColumn<String> husbandName = GeneratedColumn<String>(
    'husband_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contactNumberMeta = const VerificationMeta(
    'contactNumber',
  );
  @override
  late final GeneratedColumn<String> contactNumber = GeneratedColumn<String>(
    'contact_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    householdId,
    patientCode,
    name,
    age,
    husbandName,
    contactNumber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'women';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWoman> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('patient_code')) {
      context.handle(
        _patientCodeMeta,
        patientCode.isAcceptableOrUnknown(
          data['patient_code']!,
          _patientCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_patientCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    }
    if (data.containsKey('husband_name')) {
      context.handle(
        _husbandNameMeta,
        husbandName.isAcceptableOrUnknown(
          data['husband_name']!,
          _husbandNameMeta,
        ),
      );
    }
    if (data.containsKey('contact_number')) {
      context.handle(
        _contactNumberMeta,
        contactNumber.isAcceptableOrUnknown(
          data['contact_number']!,
          _contactNumberMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWoman map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWoman(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      patientCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      ),
      husbandName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}husband_name'],
      ),
      contactNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_number'],
      ),
    );
  }

  @override
  $WomenTable createAlias(String alias) {
    return $WomenTable(attachedDatabase, alias);
  }
}

class LocalWoman extends DataClass implements Insertable<LocalWoman> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;

  /// No foreign key: a pulled woman can arrive before her household.
  final String householdId;
  final String patientCode;
  final String name;
  final int? age;
  final String? husbandName;
  final String? contactNumber;
  const LocalWoman({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    required this.householdId,
    required this.patientCode,
    required this.name,
    this.age,
    this.husbandName,
    this.contactNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    map['household_id'] = Variable<String>(householdId);
    map['patient_code'] = Variable<String>(patientCode);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || age != null) {
      map['age'] = Variable<int>(age);
    }
    if (!nullToAbsent || husbandName != null) {
      map['husband_name'] = Variable<String>(husbandName);
    }
    if (!nullToAbsent || contactNumber != null) {
      map['contact_number'] = Variable<String>(contactNumber);
    }
    return map;
  }

  WomenCompanion toCompanion(bool nullToAbsent) {
    return WomenCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      householdId: Value(householdId),
      patientCode: Value(patientCode),
      name: Value(name),
      age: age == null && nullToAbsent ? const Value.absent() : Value(age),
      husbandName: husbandName == null && nullToAbsent
          ? const Value.absent()
          : Value(husbandName),
      contactNumber: contactNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(contactNumber),
    );
  }

  factory LocalWoman.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWoman(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      householdId: serializer.fromJson<String>(json['householdId']),
      patientCode: serializer.fromJson<String>(json['patientCode']),
      name: serializer.fromJson<String>(json['name']),
      age: serializer.fromJson<int?>(json['age']),
      husbandName: serializer.fromJson<String?>(json['husbandName']),
      contactNumber: serializer.fromJson<String?>(json['contactNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'householdId': serializer.toJson<String>(householdId),
      'patientCode': serializer.toJson<String>(patientCode),
      'name': serializer.toJson<String>(name),
      'age': serializer.toJson<int?>(age),
      'husbandName': serializer.toJson<String?>(husbandName),
      'contactNumber': serializer.toJson<String?>(contactNumber),
    };
  }

  LocalWoman copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    String? householdId,
    String? patientCode,
    String? name,
    Value<int?> age = const Value.absent(),
    Value<String?> husbandName = const Value.absent(),
    Value<String?> contactNumber = const Value.absent(),
  }) => LocalWoman(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    householdId: householdId ?? this.householdId,
    patientCode: patientCode ?? this.patientCode,
    name: name ?? this.name,
    age: age.present ? age.value : this.age,
    husbandName: husbandName.present ? husbandName.value : this.husbandName,
    contactNumber: contactNumber.present
        ? contactNumber.value
        : this.contactNumber,
  );
  LocalWoman copyWithCompanion(WomenCompanion data) {
    return LocalWoman(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      patientCode: data.patientCode.present
          ? data.patientCode.value
          : this.patientCode,
      name: data.name.present ? data.name.value : this.name,
      age: data.age.present ? data.age.value : this.age,
      husbandName: data.husbandName.present
          ? data.husbandName.value
          : this.husbandName,
      contactNumber: data.contactNumber.present
          ? data.contactNumber.value
          : this.contactNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWoman(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('householdId: $householdId, ')
          ..write('patientCode: $patientCode, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('husbandName: $husbandName, ')
          ..write('contactNumber: $contactNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    householdId,
    patientCode,
    name,
    age,
    husbandName,
    contactNumber,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWoman &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.householdId == this.householdId &&
          other.patientCode == this.patientCode &&
          other.name == this.name &&
          other.age == this.age &&
          other.husbandName == this.husbandName &&
          other.contactNumber == this.contactNumber);
}

class WomenCompanion extends UpdateCompanion<LocalWoman> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String> householdId;
  final Value<String> patientCode;
  final Value<String> name;
  final Value<int?> age;
  final Value<String?> husbandName;
  final Value<String?> contactNumber;
  final Value<int> rowid;
  const WomenCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.householdId = const Value.absent(),
    this.patientCode = const Value.absent(),
    this.name = const Value.absent(),
    this.age = const Value.absent(),
    this.husbandName = const Value.absent(),
    this.contactNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WomenCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    required String householdId,
    required String patientCode,
    required String name,
    this.age = const Value.absent(),
    this.husbandName = const Value.absent(),
    this.contactNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       householdId = Value(householdId),
       patientCode = Value(patientCode),
       name = Value(name);
  static Insertable<LocalWoman> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? householdId,
    Expression<String>? patientCode,
    Expression<String>? name,
    Expression<int>? age,
    Expression<String>? husbandName,
    Expression<String>? contactNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (householdId != null) 'household_id': householdId,
      if (patientCode != null) 'patient_code': patientCode,
      if (name != null) 'name': name,
      if (age != null) 'age': age,
      if (husbandName != null) 'husband_name': husbandName,
      if (contactNumber != null) 'contact_number': contactNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WomenCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String>? householdId,
    Value<String>? patientCode,
    Value<String>? name,
    Value<int?>? age,
    Value<String?>? husbandName,
    Value<String?>? contactNumber,
    Value<int>? rowid,
  }) {
    return WomenCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      householdId: householdId ?? this.householdId,
      patientCode: patientCode ?? this.patientCode,
      name: name ?? this.name,
      age: age ?? this.age,
      husbandName: husbandName ?? this.husbandName,
      contactNumber: contactNumber ?? this.contactNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (patientCode.present) {
      map['patient_code'] = Variable<String>(patientCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (husbandName.present) {
      map['husband_name'] = Variable<String>(husbandName.value);
    }
    if (contactNumber.present) {
      map['contact_number'] = Variable<String>(contactNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WomenCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('householdId: $householdId, ')
          ..write('patientCode: $patientCode, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('husbandName: $husbandName, ')
          ..write('contactNumber: $contactNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PregnanciesTable extends Pregnancies
    with TableInfo<$PregnanciesTable, LocalPregnancy> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PregnanciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _womanIdMeta = const VerificationMeta(
    'womanId',
  );
  @override
  late final GeneratedColumn<String> womanId = GeneratedColumn<String>(
    'woman_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registeredOnMeta = const VerificationMeta(
    'registeredOn',
  );
  @override
  late final GeneratedColumn<String> registeredOn = GeneratedColumn<String>(
    'registered_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pregnancyMonthAtRegistrationMeta =
      const VerificationMeta('pregnancyMonthAtRegistration');
  @override
  late final GeneratedColumn<int> pregnancyMonthAtRegistration =
      GeneratedColumn<int>(
        'pregnancy_month_at_registration',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _closedOnMeta = const VerificationMeta(
    'closedOn',
  );
  @override
  late final GeneratedColumn<String> closedOn = GeneratedColumn<String>(
    'closed_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lmpDateMeta = const VerificationMeta(
    'lmpDate',
  );
  @override
  late final GeneratedColumn<String> lmpDate = GeneratedColumn<String>(
    'lmp_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportedEddMeta = const VerificationMeta(
    'reportedEdd',
  );
  @override
  late final GeneratedColumn<String> reportedEdd = GeneratedColumn<String>(
    'reported_edd',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedDeliveryDateMeta =
      const VerificationMeta('estimatedDeliveryDate');
  @override
  late final GeneratedColumn<String> estimatedDeliveryDate =
      GeneratedColumn<String>(
        'estimated_delivery_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _eddBasisMeta = const VerificationMeta(
    'eddBasis',
  );
  @override
  late final GeneratedColumn<String> eddBasis = GeneratedColumn<String>(
    'edd_basis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    womanId,
    registeredOn,
    pregnancyMonthAtRegistration,
    status,
    closedOn,
    lmpDate,
    reportedEdd,
    estimatedDeliveryDate,
    eddBasis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pregnancies';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPregnancy> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('woman_id')) {
      context.handle(
        _womanIdMeta,
        womanId.isAcceptableOrUnknown(data['woman_id']!, _womanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_womanIdMeta);
    }
    if (data.containsKey('registered_on')) {
      context.handle(
        _registeredOnMeta,
        registeredOn.isAcceptableOrUnknown(
          data['registered_on']!,
          _registeredOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registeredOnMeta);
    }
    if (data.containsKey('pregnancy_month_at_registration')) {
      context.handle(
        _pregnancyMonthAtRegistrationMeta,
        pregnancyMonthAtRegistration.isAcceptableOrUnknown(
          data['pregnancy_month_at_registration']!,
          _pregnancyMonthAtRegistrationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pregnancyMonthAtRegistrationMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('closed_on')) {
      context.handle(
        _closedOnMeta,
        closedOn.isAcceptableOrUnknown(data['closed_on']!, _closedOnMeta),
      );
    }
    if (data.containsKey('lmp_date')) {
      context.handle(
        _lmpDateMeta,
        lmpDate.isAcceptableOrUnknown(data['lmp_date']!, _lmpDateMeta),
      );
    }
    if (data.containsKey('reported_edd')) {
      context.handle(
        _reportedEddMeta,
        reportedEdd.isAcceptableOrUnknown(
          data['reported_edd']!,
          _reportedEddMeta,
        ),
      );
    }
    if (data.containsKey('estimated_delivery_date')) {
      context.handle(
        _estimatedDeliveryDateMeta,
        estimatedDeliveryDate.isAcceptableOrUnknown(
          data['estimated_delivery_date']!,
          _estimatedDeliveryDateMeta,
        ),
      );
    }
    if (data.containsKey('edd_basis')) {
      context.handle(
        _eddBasisMeta,
        eddBasis.isAcceptableOrUnknown(data['edd_basis']!, _eddBasisMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPregnancy map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPregnancy(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      womanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}woman_id'],
      )!,
      registeredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registered_on'],
      )!,
      pregnancyMonthAtRegistration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pregnancy_month_at_registration'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      closedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closed_on'],
      ),
      lmpDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lmp_date'],
      ),
      reportedEdd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reported_edd'],
      ),
      estimatedDeliveryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estimated_delivery_date'],
      ),
      eddBasis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edd_basis'],
      ),
    );
  }

  @override
  $PregnanciesTable createAlias(String alias) {
    return $PregnanciesTable(attachedDatabase, alias);
  }
}

class LocalPregnancy extends DataClass implements Insertable<LocalPregnancy> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;
  final String womanId;

  /// A calendar date, YYYY-MM-DD, as the server stores it.
  final String registeredOn;
  final int pregnancyMonthAtRegistration;
  final String status;
  final String? closedOn;

  /// M2 FE-1: the estimated delivery date (YYYY-MM-DD) and what it came from
  /// (lmp, edd or month), with the LMP date or the known EDD. Null on a
  /// pregnancy saved before 22 Oct 2026 until the server's copy arrives;
  /// GestationalAge estimates it from the month meanwhile.
  final String? lmpDate;
  final String? reportedEdd;
  final String? estimatedDeliveryDate;
  final String? eddBasis;
  const LocalPregnancy({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    required this.womanId,
    required this.registeredOn,
    required this.pregnancyMonthAtRegistration,
    required this.status,
    this.closedOn,
    this.lmpDate,
    this.reportedEdd,
    this.estimatedDeliveryDate,
    this.eddBasis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    map['woman_id'] = Variable<String>(womanId);
    map['registered_on'] = Variable<String>(registeredOn);
    map['pregnancy_month_at_registration'] = Variable<int>(
      pregnancyMonthAtRegistration,
    );
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || closedOn != null) {
      map['closed_on'] = Variable<String>(closedOn);
    }
    if (!nullToAbsent || lmpDate != null) {
      map['lmp_date'] = Variable<String>(lmpDate);
    }
    if (!nullToAbsent || reportedEdd != null) {
      map['reported_edd'] = Variable<String>(reportedEdd);
    }
    if (!nullToAbsent || estimatedDeliveryDate != null) {
      map['estimated_delivery_date'] = Variable<String>(estimatedDeliveryDate);
    }
    if (!nullToAbsent || eddBasis != null) {
      map['edd_basis'] = Variable<String>(eddBasis);
    }
    return map;
  }

  PregnanciesCompanion toCompanion(bool nullToAbsent) {
    return PregnanciesCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      womanId: Value(womanId),
      registeredOn: Value(registeredOn),
      pregnancyMonthAtRegistration: Value(pregnancyMonthAtRegistration),
      status: Value(status),
      closedOn: closedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(closedOn),
      lmpDate: lmpDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lmpDate),
      reportedEdd: reportedEdd == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedEdd),
      estimatedDeliveryDate: estimatedDeliveryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedDeliveryDate),
      eddBasis: eddBasis == null && nullToAbsent
          ? const Value.absent()
          : Value(eddBasis),
    );
  }

  factory LocalPregnancy.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPregnancy(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      womanId: serializer.fromJson<String>(json['womanId']),
      registeredOn: serializer.fromJson<String>(json['registeredOn']),
      pregnancyMonthAtRegistration: serializer.fromJson<int>(
        json['pregnancyMonthAtRegistration'],
      ),
      status: serializer.fromJson<String>(json['status']),
      closedOn: serializer.fromJson<String?>(json['closedOn']),
      lmpDate: serializer.fromJson<String?>(json['lmpDate']),
      reportedEdd: serializer.fromJson<String?>(json['reportedEdd']),
      estimatedDeliveryDate: serializer.fromJson<String?>(
        json['estimatedDeliveryDate'],
      ),
      eddBasis: serializer.fromJson<String?>(json['eddBasis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'womanId': serializer.toJson<String>(womanId),
      'registeredOn': serializer.toJson<String>(registeredOn),
      'pregnancyMonthAtRegistration': serializer.toJson<int>(
        pregnancyMonthAtRegistration,
      ),
      'status': serializer.toJson<String>(status),
      'closedOn': serializer.toJson<String?>(closedOn),
      'lmpDate': serializer.toJson<String?>(lmpDate),
      'reportedEdd': serializer.toJson<String?>(reportedEdd),
      'estimatedDeliveryDate': serializer.toJson<String?>(
        estimatedDeliveryDate,
      ),
      'eddBasis': serializer.toJson<String?>(eddBasis),
    };
  }

  LocalPregnancy copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    String? womanId,
    String? registeredOn,
    int? pregnancyMonthAtRegistration,
    String? status,
    Value<String?> closedOn = const Value.absent(),
    Value<String?> lmpDate = const Value.absent(),
    Value<String?> reportedEdd = const Value.absent(),
    Value<String?> estimatedDeliveryDate = const Value.absent(),
    Value<String?> eddBasis = const Value.absent(),
  }) => LocalPregnancy(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    womanId: womanId ?? this.womanId,
    registeredOn: registeredOn ?? this.registeredOn,
    pregnancyMonthAtRegistration:
        pregnancyMonthAtRegistration ?? this.pregnancyMonthAtRegistration,
    status: status ?? this.status,
    closedOn: closedOn.present ? closedOn.value : this.closedOn,
    lmpDate: lmpDate.present ? lmpDate.value : this.lmpDate,
    reportedEdd: reportedEdd.present ? reportedEdd.value : this.reportedEdd,
    estimatedDeliveryDate: estimatedDeliveryDate.present
        ? estimatedDeliveryDate.value
        : this.estimatedDeliveryDate,
    eddBasis: eddBasis.present ? eddBasis.value : this.eddBasis,
  );
  LocalPregnancy copyWithCompanion(PregnanciesCompanion data) {
    return LocalPregnancy(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      womanId: data.womanId.present ? data.womanId.value : this.womanId,
      registeredOn: data.registeredOn.present
          ? data.registeredOn.value
          : this.registeredOn,
      pregnancyMonthAtRegistration: data.pregnancyMonthAtRegistration.present
          ? data.pregnancyMonthAtRegistration.value
          : this.pregnancyMonthAtRegistration,
      status: data.status.present ? data.status.value : this.status,
      closedOn: data.closedOn.present ? data.closedOn.value : this.closedOn,
      lmpDate: data.lmpDate.present ? data.lmpDate.value : this.lmpDate,
      reportedEdd: data.reportedEdd.present
          ? data.reportedEdd.value
          : this.reportedEdd,
      estimatedDeliveryDate: data.estimatedDeliveryDate.present
          ? data.estimatedDeliveryDate.value
          : this.estimatedDeliveryDate,
      eddBasis: data.eddBasis.present ? data.eddBasis.value : this.eddBasis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPregnancy(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('womanId: $womanId, ')
          ..write('registeredOn: $registeredOn, ')
          ..write(
            'pregnancyMonthAtRegistration: $pregnancyMonthAtRegistration, ',
          )
          ..write('status: $status, ')
          ..write('closedOn: $closedOn, ')
          ..write('lmpDate: $lmpDate, ')
          ..write('reportedEdd: $reportedEdd, ')
          ..write('estimatedDeliveryDate: $estimatedDeliveryDate, ')
          ..write('eddBasis: $eddBasis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    womanId,
    registeredOn,
    pregnancyMonthAtRegistration,
    status,
    closedOn,
    lmpDate,
    reportedEdd,
    estimatedDeliveryDate,
    eddBasis,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPregnancy &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.womanId == this.womanId &&
          other.registeredOn == this.registeredOn &&
          other.pregnancyMonthAtRegistration ==
              this.pregnancyMonthAtRegistration &&
          other.status == this.status &&
          other.closedOn == this.closedOn &&
          other.lmpDate == this.lmpDate &&
          other.reportedEdd == this.reportedEdd &&
          other.estimatedDeliveryDate == this.estimatedDeliveryDate &&
          other.eddBasis == this.eddBasis);
}

class PregnanciesCompanion extends UpdateCompanion<LocalPregnancy> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String> womanId;
  final Value<String> registeredOn;
  final Value<int> pregnancyMonthAtRegistration;
  final Value<String> status;
  final Value<String?> closedOn;
  final Value<String?> lmpDate;
  final Value<String?> reportedEdd;
  final Value<String?> estimatedDeliveryDate;
  final Value<String?> eddBasis;
  final Value<int> rowid;
  const PregnanciesCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.womanId = const Value.absent(),
    this.registeredOn = const Value.absent(),
    this.pregnancyMonthAtRegistration = const Value.absent(),
    this.status = const Value.absent(),
    this.closedOn = const Value.absent(),
    this.lmpDate = const Value.absent(),
    this.reportedEdd = const Value.absent(),
    this.estimatedDeliveryDate = const Value.absent(),
    this.eddBasis = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PregnanciesCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    required String womanId,
    required String registeredOn,
    required int pregnancyMonthAtRegistration,
    this.status = const Value.absent(),
    this.closedOn = const Value.absent(),
    this.lmpDate = const Value.absent(),
    this.reportedEdd = const Value.absent(),
    this.estimatedDeliveryDate = const Value.absent(),
    this.eddBasis = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       womanId = Value(womanId),
       registeredOn = Value(registeredOn),
       pregnancyMonthAtRegistration = Value(pregnancyMonthAtRegistration);
  static Insertable<LocalPregnancy> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? womanId,
    Expression<String>? registeredOn,
    Expression<int>? pregnancyMonthAtRegistration,
    Expression<String>? status,
    Expression<String>? closedOn,
    Expression<String>? lmpDate,
    Expression<String>? reportedEdd,
    Expression<String>? estimatedDeliveryDate,
    Expression<String>? eddBasis,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (womanId != null) 'woman_id': womanId,
      if (registeredOn != null) 'registered_on': registeredOn,
      if (pregnancyMonthAtRegistration != null)
        'pregnancy_month_at_registration': pregnancyMonthAtRegistration,
      if (status != null) 'status': status,
      if (closedOn != null) 'closed_on': closedOn,
      if (lmpDate != null) 'lmp_date': lmpDate,
      if (reportedEdd != null) 'reported_edd': reportedEdd,
      if (estimatedDeliveryDate != null)
        'estimated_delivery_date': estimatedDeliveryDate,
      if (eddBasis != null) 'edd_basis': eddBasis,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PregnanciesCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String>? womanId,
    Value<String>? registeredOn,
    Value<int>? pregnancyMonthAtRegistration,
    Value<String>? status,
    Value<String?>? closedOn,
    Value<String?>? lmpDate,
    Value<String?>? reportedEdd,
    Value<String?>? estimatedDeliveryDate,
    Value<String?>? eddBasis,
    Value<int>? rowid,
  }) {
    return PregnanciesCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      womanId: womanId ?? this.womanId,
      registeredOn: registeredOn ?? this.registeredOn,
      pregnancyMonthAtRegistration:
          pregnancyMonthAtRegistration ?? this.pregnancyMonthAtRegistration,
      status: status ?? this.status,
      closedOn: closedOn ?? this.closedOn,
      lmpDate: lmpDate ?? this.lmpDate,
      reportedEdd: reportedEdd ?? this.reportedEdd,
      estimatedDeliveryDate:
          estimatedDeliveryDate ?? this.estimatedDeliveryDate,
      eddBasis: eddBasis ?? this.eddBasis,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (womanId.present) {
      map['woman_id'] = Variable<String>(womanId.value);
    }
    if (registeredOn.present) {
      map['registered_on'] = Variable<String>(registeredOn.value);
    }
    if (pregnancyMonthAtRegistration.present) {
      map['pregnancy_month_at_registration'] = Variable<int>(
        pregnancyMonthAtRegistration.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (closedOn.present) {
      map['closed_on'] = Variable<String>(closedOn.value);
    }
    if (lmpDate.present) {
      map['lmp_date'] = Variable<String>(lmpDate.value);
    }
    if (reportedEdd.present) {
      map['reported_edd'] = Variable<String>(reportedEdd.value);
    }
    if (estimatedDeliveryDate.present) {
      map['estimated_delivery_date'] = Variable<String>(
        estimatedDeliveryDate.value,
      );
    }
    if (eddBasis.present) {
      map['edd_basis'] = Variable<String>(eddBasis.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PregnanciesCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('womanId: $womanId, ')
          ..write('registeredOn: $registeredOn, ')
          ..write(
            'pregnancyMonthAtRegistration: $pregnancyMonthAtRegistration, ',
          )
          ..write('status: $status, ')
          ..write('closedOn: $closedOn, ')
          ..write('lmpDate: $lmpDate, ')
          ..write('reportedEdd: $reportedEdd, ')
          ..write('estimatedDeliveryDate: $estimatedDeliveryDate, ')
          ..write('eddBasis: $eddBasis, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObstetricHistoryTable extends ObstetricHistory
    with TableInfo<$ObstetricHistoryTable, LocalObstetricHistory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObstetricHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _womanIdMeta = const VerificationMeta(
    'womanId',
  );
  @override
  late final GeneratedColumn<String> womanId = GeneratedColumn<String>(
    'woman_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousPregnanciesMeta =
      const VerificationMeta('previousPregnancies');
  @override
  late final GeneratedColumn<int> previousPregnancies = GeneratedColumn<int>(
    'previous_pregnancies',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _previousCSectionsMeta = const VerificationMeta(
    'previousCSections',
  );
  @override
  late final GeneratedColumn<int> previousCSections = GeneratedColumn<int>(
    'previous_c_sections',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stillbirthsMeta = const VerificationMeta(
    'stillbirths',
  );
  @override
  late final GeneratedColumn<int> stillbirths = GeneratedColumn<int>(
    'stillbirths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _knownConditionsMeta = const VerificationMeta(
    'knownConditions',
  );
  @override
  late final GeneratedColumn<String> knownConditions = GeneratedColumn<String>(
    'known_conditions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    womanId,
    previousPregnancies,
    previousCSections,
    stillbirths,
    knownConditions,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'obstetric_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalObstetricHistory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('woman_id')) {
      context.handle(
        _womanIdMeta,
        womanId.isAcceptableOrUnknown(data['woman_id']!, _womanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_womanIdMeta);
    }
    if (data.containsKey('previous_pregnancies')) {
      context.handle(
        _previousPregnanciesMeta,
        previousPregnancies.isAcceptableOrUnknown(
          data['previous_pregnancies']!,
          _previousPregnanciesMeta,
        ),
      );
    }
    if (data.containsKey('previous_c_sections')) {
      context.handle(
        _previousCSectionsMeta,
        previousCSections.isAcceptableOrUnknown(
          data['previous_c_sections']!,
          _previousCSectionsMeta,
        ),
      );
    }
    if (data.containsKey('stillbirths')) {
      context.handle(
        _stillbirthsMeta,
        stillbirths.isAcceptableOrUnknown(
          data['stillbirths']!,
          _stillbirthsMeta,
        ),
      );
    }
    if (data.containsKey('known_conditions')) {
      context.handle(
        _knownConditionsMeta,
        knownConditions.isAcceptableOrUnknown(
          data['known_conditions']!,
          _knownConditionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalObstetricHistory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalObstetricHistory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      womanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}woman_id'],
      )!,
      previousPregnancies: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_pregnancies'],
      )!,
      previousCSections: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_c_sections'],
      )!,
      stillbirths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stillbirths'],
      )!,
      knownConditions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}known_conditions'],
      ),
    );
  }

  @override
  $ObstetricHistoryTable createAlias(String alias) {
    return $ObstetricHistoryTable(attachedDatabase, alias);
  }
}

class LocalObstetricHistory extends DataClass
    implements Insertable<LocalObstetricHistory> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;
  final String womanId;
  final int previousPregnancies;
  final int previousCSections;
  final int stillbirths;
  final String? knownConditions;
  const LocalObstetricHistory({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    required this.womanId,
    required this.previousPregnancies,
    required this.previousCSections,
    required this.stillbirths,
    this.knownConditions,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    map['woman_id'] = Variable<String>(womanId);
    map['previous_pregnancies'] = Variable<int>(previousPregnancies);
    map['previous_c_sections'] = Variable<int>(previousCSections);
    map['stillbirths'] = Variable<int>(stillbirths);
    if (!nullToAbsent || knownConditions != null) {
      map['known_conditions'] = Variable<String>(knownConditions);
    }
    return map;
  }

  ObstetricHistoryCompanion toCompanion(bool nullToAbsent) {
    return ObstetricHistoryCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      womanId: Value(womanId),
      previousPregnancies: Value(previousPregnancies),
      previousCSections: Value(previousCSections),
      stillbirths: Value(stillbirths),
      knownConditions: knownConditions == null && nullToAbsent
          ? const Value.absent()
          : Value(knownConditions),
    );
  }

  factory LocalObstetricHistory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalObstetricHistory(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      womanId: serializer.fromJson<String>(json['womanId']),
      previousPregnancies: serializer.fromJson<int>(
        json['previousPregnancies'],
      ),
      previousCSections: serializer.fromJson<int>(json['previousCSections']),
      stillbirths: serializer.fromJson<int>(json['stillbirths']),
      knownConditions: serializer.fromJson<String?>(json['knownConditions']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'womanId': serializer.toJson<String>(womanId),
      'previousPregnancies': serializer.toJson<int>(previousPregnancies),
      'previousCSections': serializer.toJson<int>(previousCSections),
      'stillbirths': serializer.toJson<int>(stillbirths),
      'knownConditions': serializer.toJson<String?>(knownConditions),
    };
  }

  LocalObstetricHistory copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    String? womanId,
    int? previousPregnancies,
    int? previousCSections,
    int? stillbirths,
    Value<String?> knownConditions = const Value.absent(),
  }) => LocalObstetricHistory(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    womanId: womanId ?? this.womanId,
    previousPregnancies: previousPregnancies ?? this.previousPregnancies,
    previousCSections: previousCSections ?? this.previousCSections,
    stillbirths: stillbirths ?? this.stillbirths,
    knownConditions: knownConditions.present
        ? knownConditions.value
        : this.knownConditions,
  );
  LocalObstetricHistory copyWithCompanion(ObstetricHistoryCompanion data) {
    return LocalObstetricHistory(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      womanId: data.womanId.present ? data.womanId.value : this.womanId,
      previousPregnancies: data.previousPregnancies.present
          ? data.previousPregnancies.value
          : this.previousPregnancies,
      previousCSections: data.previousCSections.present
          ? data.previousCSections.value
          : this.previousCSections,
      stillbirths: data.stillbirths.present
          ? data.stillbirths.value
          : this.stillbirths,
      knownConditions: data.knownConditions.present
          ? data.knownConditions.value
          : this.knownConditions,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalObstetricHistory(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('womanId: $womanId, ')
          ..write('previousPregnancies: $previousPregnancies, ')
          ..write('previousCSections: $previousCSections, ')
          ..write('stillbirths: $stillbirths, ')
          ..write('knownConditions: $knownConditions')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    womanId,
    previousPregnancies,
    previousCSections,
    stillbirths,
    knownConditions,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalObstetricHistory &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.womanId == this.womanId &&
          other.previousPregnancies == this.previousPregnancies &&
          other.previousCSections == this.previousCSections &&
          other.stillbirths == this.stillbirths &&
          other.knownConditions == this.knownConditions);
}

class ObstetricHistoryCompanion extends UpdateCompanion<LocalObstetricHistory> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String> womanId;
  final Value<int> previousPregnancies;
  final Value<int> previousCSections;
  final Value<int> stillbirths;
  final Value<String?> knownConditions;
  final Value<int> rowid;
  const ObstetricHistoryCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.womanId = const Value.absent(),
    this.previousPregnancies = const Value.absent(),
    this.previousCSections = const Value.absent(),
    this.stillbirths = const Value.absent(),
    this.knownConditions = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObstetricHistoryCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    required String womanId,
    this.previousPregnancies = const Value.absent(),
    this.previousCSections = const Value.absent(),
    this.stillbirths = const Value.absent(),
    this.knownConditions = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       womanId = Value(womanId);
  static Insertable<LocalObstetricHistory> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? womanId,
    Expression<int>? previousPregnancies,
    Expression<int>? previousCSections,
    Expression<int>? stillbirths,
    Expression<String>? knownConditions,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (womanId != null) 'woman_id': womanId,
      if (previousPregnancies != null)
        'previous_pregnancies': previousPregnancies,
      if (previousCSections != null) 'previous_c_sections': previousCSections,
      if (stillbirths != null) 'stillbirths': stillbirths,
      if (knownConditions != null) 'known_conditions': knownConditions,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObstetricHistoryCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String>? womanId,
    Value<int>? previousPregnancies,
    Value<int>? previousCSections,
    Value<int>? stillbirths,
    Value<String?>? knownConditions,
    Value<int>? rowid,
  }) {
    return ObstetricHistoryCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      womanId: womanId ?? this.womanId,
      previousPregnancies: previousPregnancies ?? this.previousPregnancies,
      previousCSections: previousCSections ?? this.previousCSections,
      stillbirths: stillbirths ?? this.stillbirths,
      knownConditions: knownConditions ?? this.knownConditions,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (womanId.present) {
      map['woman_id'] = Variable<String>(womanId.value);
    }
    if (previousPregnancies.present) {
      map['previous_pregnancies'] = Variable<int>(previousPregnancies.value);
    }
    if (previousCSections.present) {
      map['previous_c_sections'] = Variable<int>(previousCSections.value);
    }
    if (stillbirths.present) {
      map['stillbirths'] = Variable<int>(stillbirths.value);
    }
    if (knownConditions.present) {
      map['known_conditions'] = Variable<String>(knownConditions.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObstetricHistoryCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('womanId: $womanId, ')
          ..write('previousPregnancies: $previousPregnancies, ')
          ..write('previousCSections: $previousCSections, ')
          ..write('stillbirths: $stillbirths, ')
          ..write('knownConditions: $knownConditions, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitsTable extends Visits with TableInfo<$VisitsTable, LocalVisit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pregnancyIdMeta = const VerificationMeta(
    'pregnancyId',
  );
  @override
  late final GeneratedColumn<String> pregnancyId = GeneratedColumn<String>(
    'pregnancy_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visitedAtMeta = const VerificationMeta(
    'visitedAt',
  );
  @override
  late final GeneratedColumn<DateTime> visitedAt = GeneratedColumn<DateTime>(
    'visited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _systolicBpMmhgMeta = const VerificationMeta(
    'systolicBpMmhg',
  );
  @override
  late final GeneratedColumn<int> systolicBpMmhg = GeneratedColumn<int>(
    'systolic_bp_mmhg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diastolicBpMmhgMeta = const VerificationMeta(
    'diastolicBpMmhg',
  );
  @override
  late final GeneratedColumn<int> diastolicBpMmhg = GeneratedColumn<int>(
    'diastolic_bp_mmhg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temperatureCMeta = const VerificationMeta(
    'temperatureC',
  );
  @override
  late final GeneratedColumn<double> temperatureC = GeneratedColumn<double>(
    'temperature_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseBpmMeta = const VerificationMeta(
    'pulseBpm',
  );
  @override
  late final GeneratedColumn<int> pulseBpm = GeneratedColumn<int>(
    'pulse_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bloodSugarValueMeta = const VerificationMeta(
    'bloodSugarValue',
  );
  @override
  late final GeneratedColumn<double> bloodSugarValue = GeneratedColumn<double>(
    'blood_sugar_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bloodSugarUnitMeta = const VerificationMeta(
    'bloodSugarUnit',
  );
  @override
  late final GeneratedColumn<String> bloodSugarUnit = GeneratedColumn<String>(
    'blood_sugar_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bloodSugarMeasuredOnMeta =
      const VerificationMeta('bloodSugarMeasuredOn');
  @override
  late final GeneratedColumn<String> bloodSugarMeasuredOn =
      GeneratedColumn<String>(
        'blood_sugar_measured_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _bloodSugarSourceMeta = const VerificationMeta(
    'bloodSugarSource',
  );
  @override
  late final GeneratedColumn<String> bloodSugarSource = GeneratedColumn<String>(
    'blood_sugar_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bloodSugarFastingMeta = const VerificationMeta(
    'bloodSugarFasting',
  );
  @override
  late final GeneratedColumn<bool> bloodSugarFasting = GeneratedColumn<bool>(
    'blood_sugar_fasting',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blood_sugar_fasting" IN (0, 1))',
    ),
  );
  static const VerificationMeta _fetalMovementMeta = const VerificationMeta(
    'fetalMovement',
  );
  @override
  late final GeneratedColumn<String> fetalMovement = GeneratedColumn<String>(
    'fetal_movement',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _swellingMeta = const VerificationMeta(
    'swelling',
  );
  @override
  late final GeneratedColumn<bool> swelling = GeneratedColumn<bool>(
    'swelling',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("swelling" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _bleedingMeta = const VerificationMeta(
    'bleeding',
  );
  @override
  late final GeneratedColumn<bool> bleeding = GeneratedColumn<bool>(
    'bleeding',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bleeding" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _feverMeta = const VerificationMeta('fever');
  @override
  late final GeneratedColumn<bool> fever = GeneratedColumn<bool>(
    'fever',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fever" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _anaemiaSignsMeta = const VerificationMeta(
    'anaemiaSigns',
  );
  @override
  late final GeneratedColumn<String> anaemiaSigns = GeneratedColumn<String>(
    'anaemia_signs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _urineSymptomsMeta = const VerificationMeta(
    'urineSymptoms',
  );
  @override
  late final GeneratedColumn<bool> urineSymptoms = GeneratedColumn<bool>(
    'urine_symptoms',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("urine_symptoms" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _convulsionsMeta = const VerificationMeta(
    'convulsions',
  );
  @override
  late final GeneratedColumn<bool> convulsions = GeneratedColumn<bool>(
    'convulsions',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("convulsions" IN (0, 1))',
    ),
  );
  static const VerificationMeta _severeHeadacheMeta = const VerificationMeta(
    'severeHeadache',
  );
  @override
  late final GeneratedColumn<bool> severeHeadache = GeneratedColumn<bool>(
    'severe_headache',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("severe_headache" IN (0, 1))',
    ),
  );
  static const VerificationMeta _blurredVisionMeta = const VerificationMeta(
    'blurredVision',
  );
  @override
  late final GeneratedColumn<bool> blurredVision = GeneratedColumn<bool>(
    'blurred_vision',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blurred_vision" IN (0, 1))',
    ),
  );
  static const VerificationMeta _severeAbdominalPainMeta =
      const VerificationMeta('severeAbdominalPain');
  @override
  late final GeneratedColumn<bool> severeAbdominalPain = GeneratedColumn<bool>(
    'severe_abdominal_pain',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("severe_abdominal_pain" IN (0, 1))',
    ),
  );
  static const VerificationMeta _fastBreathingMeta = const VerificationMeta(
    'fastBreathing',
  );
  @override
  late final GeneratedColumn<bool> fastBreathing = GeneratedColumn<bool>(
    'fast_breathing',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fast_breathing" IN (0, 1))',
    ),
  );
  static const VerificationMeta _feverWithWeaknessMeta = const VerificationMeta(
    'feverWithWeakness',
  );
  @override
  late final GeneratedColumn<bool> feverWithWeakness = GeneratedColumn<bool>(
    'fever_with_weakness',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fever_with_weakness" IN (0, 1))',
    ),
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    pregnancyId,
    visitedAt,
    systolicBpMmhg,
    diastolicBpMmhg,
    weightKg,
    temperatureC,
    pulseBpm,
    bloodSugarValue,
    bloodSugarUnit,
    bloodSugarMeasuredOn,
    bloodSugarSource,
    bloodSugarFasting,
    fetalMovement,
    swelling,
    bleeding,
    fever,
    anaemiaSigns,
    urineSymptoms,
    convulsions,
    severeHeadache,
    blurredVision,
    severeAbdominalPain,
    fastBreathing,
    feverWithWeakness,
    conflictId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalVisit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('pregnancy_id')) {
      context.handle(
        _pregnancyIdMeta,
        pregnancyId.isAcceptableOrUnknown(
          data['pregnancy_id']!,
          _pregnancyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pregnancyIdMeta);
    }
    if (data.containsKey('visited_at')) {
      context.handle(
        _visitedAtMeta,
        visitedAt.isAcceptableOrUnknown(data['visited_at']!, _visitedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_visitedAtMeta);
    }
    if (data.containsKey('systolic_bp_mmhg')) {
      context.handle(
        _systolicBpMmhgMeta,
        systolicBpMmhg.isAcceptableOrUnknown(
          data['systolic_bp_mmhg']!,
          _systolicBpMmhgMeta,
        ),
      );
    }
    if (data.containsKey('diastolic_bp_mmhg')) {
      context.handle(
        _diastolicBpMmhgMeta,
        diastolicBpMmhg.isAcceptableOrUnknown(
          data['diastolic_bp_mmhg']!,
          _diastolicBpMmhgMeta,
        ),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('temperature_c')) {
      context.handle(
        _temperatureCMeta,
        temperatureC.isAcceptableOrUnknown(
          data['temperature_c']!,
          _temperatureCMeta,
        ),
      );
    }
    if (data.containsKey('pulse_bpm')) {
      context.handle(
        _pulseBpmMeta,
        pulseBpm.isAcceptableOrUnknown(data['pulse_bpm']!, _pulseBpmMeta),
      );
    }
    if (data.containsKey('blood_sugar_value')) {
      context.handle(
        _bloodSugarValueMeta,
        bloodSugarValue.isAcceptableOrUnknown(
          data['blood_sugar_value']!,
          _bloodSugarValueMeta,
        ),
      );
    }
    if (data.containsKey('blood_sugar_unit')) {
      context.handle(
        _bloodSugarUnitMeta,
        bloodSugarUnit.isAcceptableOrUnknown(
          data['blood_sugar_unit']!,
          _bloodSugarUnitMeta,
        ),
      );
    }
    if (data.containsKey('blood_sugar_measured_on')) {
      context.handle(
        _bloodSugarMeasuredOnMeta,
        bloodSugarMeasuredOn.isAcceptableOrUnknown(
          data['blood_sugar_measured_on']!,
          _bloodSugarMeasuredOnMeta,
        ),
      );
    }
    if (data.containsKey('blood_sugar_source')) {
      context.handle(
        _bloodSugarSourceMeta,
        bloodSugarSource.isAcceptableOrUnknown(
          data['blood_sugar_source']!,
          _bloodSugarSourceMeta,
        ),
      );
    }
    if (data.containsKey('blood_sugar_fasting')) {
      context.handle(
        _bloodSugarFastingMeta,
        bloodSugarFasting.isAcceptableOrUnknown(
          data['blood_sugar_fasting']!,
          _bloodSugarFastingMeta,
        ),
      );
    }
    if (data.containsKey('fetal_movement')) {
      context.handle(
        _fetalMovementMeta,
        fetalMovement.isAcceptableOrUnknown(
          data['fetal_movement']!,
          _fetalMovementMeta,
        ),
      );
    }
    if (data.containsKey('swelling')) {
      context.handle(
        _swellingMeta,
        swelling.isAcceptableOrUnknown(data['swelling']!, _swellingMeta),
      );
    }
    if (data.containsKey('bleeding')) {
      context.handle(
        _bleedingMeta,
        bleeding.isAcceptableOrUnknown(data['bleeding']!, _bleedingMeta),
      );
    }
    if (data.containsKey('fever')) {
      context.handle(
        _feverMeta,
        fever.isAcceptableOrUnknown(data['fever']!, _feverMeta),
      );
    }
    if (data.containsKey('anaemia_signs')) {
      context.handle(
        _anaemiaSignsMeta,
        anaemiaSigns.isAcceptableOrUnknown(
          data['anaemia_signs']!,
          _anaemiaSignsMeta,
        ),
      );
    }
    if (data.containsKey('urine_symptoms')) {
      context.handle(
        _urineSymptomsMeta,
        urineSymptoms.isAcceptableOrUnknown(
          data['urine_symptoms']!,
          _urineSymptomsMeta,
        ),
      );
    }
    if (data.containsKey('convulsions')) {
      context.handle(
        _convulsionsMeta,
        convulsions.isAcceptableOrUnknown(
          data['convulsions']!,
          _convulsionsMeta,
        ),
      );
    }
    if (data.containsKey('severe_headache')) {
      context.handle(
        _severeHeadacheMeta,
        severeHeadache.isAcceptableOrUnknown(
          data['severe_headache']!,
          _severeHeadacheMeta,
        ),
      );
    }
    if (data.containsKey('blurred_vision')) {
      context.handle(
        _blurredVisionMeta,
        blurredVision.isAcceptableOrUnknown(
          data['blurred_vision']!,
          _blurredVisionMeta,
        ),
      );
    }
    if (data.containsKey('severe_abdominal_pain')) {
      context.handle(
        _severeAbdominalPainMeta,
        severeAbdominalPain.isAcceptableOrUnknown(
          data['severe_abdominal_pain']!,
          _severeAbdominalPainMeta,
        ),
      );
    }
    if (data.containsKey('fast_breathing')) {
      context.handle(
        _fastBreathingMeta,
        fastBreathing.isAcceptableOrUnknown(
          data['fast_breathing']!,
          _fastBreathingMeta,
        ),
      );
    }
    if (data.containsKey('fever_with_weakness')) {
      context.handle(
        _feverWithWeaknessMeta,
        feverWithWeakness.isAcceptableOrUnknown(
          data['fever_with_weakness']!,
          _feverWithWeaknessMeta,
        ),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalVisit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalVisit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      pregnancyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pregnancy_id'],
      )!,
      visitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}visited_at'],
      )!,
      systolicBpMmhg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}systolic_bp_mmhg'],
      ),
      diastolicBpMmhg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diastolic_bp_mmhg'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      temperatureC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature_c'],
      ),
      pulseBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_bpm'],
      ),
      bloodSugarValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}blood_sugar_value'],
      ),
      bloodSugarUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blood_sugar_unit'],
      ),
      bloodSugarMeasuredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blood_sugar_measured_on'],
      ),
      bloodSugarSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blood_sugar_source'],
      ),
      bloodSugarFasting: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blood_sugar_fasting'],
      ),
      fetalMovement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fetal_movement'],
      ),
      swelling: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}swelling'],
      )!,
      bleeding: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bleeding'],
      )!,
      fever: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fever'],
      )!,
      anaemiaSigns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anaemia_signs'],
      )!,
      urineSymptoms: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}urine_symptoms'],
      )!,
      convulsions: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}convulsions'],
      ),
      severeHeadache: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}severe_headache'],
      ),
      blurredVision: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blurred_vision'],
      ),
      severeAbdominalPain: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}severe_abdominal_pain'],
      ),
      fastBreathing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fast_breathing'],
      ),
      feverWithWeakness: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fever_with_weakness'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
    );
  }

  @override
  $VisitsTable createAlias(String alias) {
    return $VisitsTable(attachedDatabase, alias);
  }
}

class LocalVisit extends DataClass implements Insertable<LocalVisit> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String pregnancyId;

  /// Device clock: shown and counted, never used to order or resolve records (LI-7).
  final DateTime visitedAt;
  final int? systolicBpMmhg;
  final int? diastolicBpMmhg;
  final double? weightKg;
  final double? temperatureC;
  final int? pulseBpm;

  /// Blood sugar in the unit it was recorded in (M3 FE-1): the value, its unit
  /// (mmol_l or mg_dl), the day it was measured (YYYY-MM-DD) and its source
  /// (glucometer or lab_report); the details are set only with a value.
  final double? bloodSugarValue;
  final String? bloodSugarUnit;
  final String? bloodSugarMeasuredOn;
  final String? bloodSugarSource;

  /// Whether the reading was taken fasting; null when not asked or not known.
  /// The six-feature model reads fasting readings only (M4 FE-1).
  final bool? bloodSugarFasting;

  /// normal, reduced or absent; null when not assessed, or not yet applicable
  /// (before the gestational age in the Clinical Rules Table).
  final String? fetalMovement;
  final bool swelling;
  final bool bleeding;
  final bool fever;

  /// none, present or severe.
  final String anaemiaSigns;
  final bool urineSymptoms;

  /// The danger-sign checklist (M3 FE-1, M4 FE-4): yes or no; null means not
  /// asked (visits recorded before the checklist existed).
  final bool? convulsions;
  final bool? severeHeadache;
  final bool? blurredVision;
  final bool? severeAbdominalPain;
  final bool? fastBreathing;
  final bool? feverWithWeakness;

  /// Set when the server holds this visit for supervisor review (M3 FE-2).
  /// Cleared when the supervisor's decision arrives by pull.
  final String? conflictId;
  const LocalVisit({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    required this.pregnancyId,
    required this.visitedAt,
    this.systolicBpMmhg,
    this.diastolicBpMmhg,
    this.weightKg,
    this.temperatureC,
    this.pulseBpm,
    this.bloodSugarValue,
    this.bloodSugarUnit,
    this.bloodSugarMeasuredOn,
    this.bloodSugarSource,
    this.bloodSugarFasting,
    this.fetalMovement,
    required this.swelling,
    required this.bleeding,
    required this.fever,
    required this.anaemiaSigns,
    required this.urineSymptoms,
    this.convulsions,
    this.severeHeadache,
    this.blurredVision,
    this.severeAbdominalPain,
    this.fastBreathing,
    this.feverWithWeakness,
    this.conflictId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    map['pregnancy_id'] = Variable<String>(pregnancyId);
    map['visited_at'] = Variable<DateTime>(visitedAt);
    if (!nullToAbsent || systolicBpMmhg != null) {
      map['systolic_bp_mmhg'] = Variable<int>(systolicBpMmhg);
    }
    if (!nullToAbsent || diastolicBpMmhg != null) {
      map['diastolic_bp_mmhg'] = Variable<int>(diastolicBpMmhg);
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || temperatureC != null) {
      map['temperature_c'] = Variable<double>(temperatureC);
    }
    if (!nullToAbsent || pulseBpm != null) {
      map['pulse_bpm'] = Variable<int>(pulseBpm);
    }
    if (!nullToAbsent || bloodSugarValue != null) {
      map['blood_sugar_value'] = Variable<double>(bloodSugarValue);
    }
    if (!nullToAbsent || bloodSugarUnit != null) {
      map['blood_sugar_unit'] = Variable<String>(bloodSugarUnit);
    }
    if (!nullToAbsent || bloodSugarMeasuredOn != null) {
      map['blood_sugar_measured_on'] = Variable<String>(bloodSugarMeasuredOn);
    }
    if (!nullToAbsent || bloodSugarSource != null) {
      map['blood_sugar_source'] = Variable<String>(bloodSugarSource);
    }
    if (!nullToAbsent || bloodSugarFasting != null) {
      map['blood_sugar_fasting'] = Variable<bool>(bloodSugarFasting);
    }
    if (!nullToAbsent || fetalMovement != null) {
      map['fetal_movement'] = Variable<String>(fetalMovement);
    }
    map['swelling'] = Variable<bool>(swelling);
    map['bleeding'] = Variable<bool>(bleeding);
    map['fever'] = Variable<bool>(fever);
    map['anaemia_signs'] = Variable<String>(anaemiaSigns);
    map['urine_symptoms'] = Variable<bool>(urineSymptoms);
    if (!nullToAbsent || convulsions != null) {
      map['convulsions'] = Variable<bool>(convulsions);
    }
    if (!nullToAbsent || severeHeadache != null) {
      map['severe_headache'] = Variable<bool>(severeHeadache);
    }
    if (!nullToAbsent || blurredVision != null) {
      map['blurred_vision'] = Variable<bool>(blurredVision);
    }
    if (!nullToAbsent || severeAbdominalPain != null) {
      map['severe_abdominal_pain'] = Variable<bool>(severeAbdominalPain);
    }
    if (!nullToAbsent || fastBreathing != null) {
      map['fast_breathing'] = Variable<bool>(fastBreathing);
    }
    if (!nullToAbsent || feverWithWeakness != null) {
      map['fever_with_weakness'] = Variable<bool>(feverWithWeakness);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    return map;
  }

  VisitsCompanion toCompanion(bool nullToAbsent) {
    return VisitsCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      pregnancyId: Value(pregnancyId),
      visitedAt: Value(visitedAt),
      systolicBpMmhg: systolicBpMmhg == null && nullToAbsent
          ? const Value.absent()
          : Value(systolicBpMmhg),
      diastolicBpMmhg: diastolicBpMmhg == null && nullToAbsent
          ? const Value.absent()
          : Value(diastolicBpMmhg),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      temperatureC: temperatureC == null && nullToAbsent
          ? const Value.absent()
          : Value(temperatureC),
      pulseBpm: pulseBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseBpm),
      bloodSugarValue: bloodSugarValue == null && nullToAbsent
          ? const Value.absent()
          : Value(bloodSugarValue),
      bloodSugarUnit: bloodSugarUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(bloodSugarUnit),
      bloodSugarMeasuredOn: bloodSugarMeasuredOn == null && nullToAbsent
          ? const Value.absent()
          : Value(bloodSugarMeasuredOn),
      bloodSugarSource: bloodSugarSource == null && nullToAbsent
          ? const Value.absent()
          : Value(bloodSugarSource),
      bloodSugarFasting: bloodSugarFasting == null && nullToAbsent
          ? const Value.absent()
          : Value(bloodSugarFasting),
      fetalMovement: fetalMovement == null && nullToAbsent
          ? const Value.absent()
          : Value(fetalMovement),
      swelling: Value(swelling),
      bleeding: Value(bleeding),
      fever: Value(fever),
      anaemiaSigns: Value(anaemiaSigns),
      urineSymptoms: Value(urineSymptoms),
      convulsions: convulsions == null && nullToAbsent
          ? const Value.absent()
          : Value(convulsions),
      severeHeadache: severeHeadache == null && nullToAbsent
          ? const Value.absent()
          : Value(severeHeadache),
      blurredVision: blurredVision == null && nullToAbsent
          ? const Value.absent()
          : Value(blurredVision),
      severeAbdominalPain: severeAbdominalPain == null && nullToAbsent
          ? const Value.absent()
          : Value(severeAbdominalPain),
      fastBreathing: fastBreathing == null && nullToAbsent
          ? const Value.absent()
          : Value(fastBreathing),
      feverWithWeakness: feverWithWeakness == null && nullToAbsent
          ? const Value.absent()
          : Value(feverWithWeakness),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
    );
  }

  factory LocalVisit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalVisit(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      pregnancyId: serializer.fromJson<String>(json['pregnancyId']),
      visitedAt: serializer.fromJson<DateTime>(json['visitedAt']),
      systolicBpMmhg: serializer.fromJson<int?>(json['systolicBpMmhg']),
      diastolicBpMmhg: serializer.fromJson<int?>(json['diastolicBpMmhg']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      temperatureC: serializer.fromJson<double?>(json['temperatureC']),
      pulseBpm: serializer.fromJson<int?>(json['pulseBpm']),
      bloodSugarValue: serializer.fromJson<double?>(json['bloodSugarValue']),
      bloodSugarUnit: serializer.fromJson<String?>(json['bloodSugarUnit']),
      bloodSugarMeasuredOn: serializer.fromJson<String?>(
        json['bloodSugarMeasuredOn'],
      ),
      bloodSugarSource: serializer.fromJson<String?>(json['bloodSugarSource']),
      bloodSugarFasting: serializer.fromJson<bool?>(json['bloodSugarFasting']),
      fetalMovement: serializer.fromJson<String?>(json['fetalMovement']),
      swelling: serializer.fromJson<bool>(json['swelling']),
      bleeding: serializer.fromJson<bool>(json['bleeding']),
      fever: serializer.fromJson<bool>(json['fever']),
      anaemiaSigns: serializer.fromJson<String>(json['anaemiaSigns']),
      urineSymptoms: serializer.fromJson<bool>(json['urineSymptoms']),
      convulsions: serializer.fromJson<bool?>(json['convulsions']),
      severeHeadache: serializer.fromJson<bool?>(json['severeHeadache']),
      blurredVision: serializer.fromJson<bool?>(json['blurredVision']),
      severeAbdominalPain: serializer.fromJson<bool?>(
        json['severeAbdominalPain'],
      ),
      fastBreathing: serializer.fromJson<bool?>(json['fastBreathing']),
      feverWithWeakness: serializer.fromJson<bool?>(json['feverWithWeakness']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'pregnancyId': serializer.toJson<String>(pregnancyId),
      'visitedAt': serializer.toJson<DateTime>(visitedAt),
      'systolicBpMmhg': serializer.toJson<int?>(systolicBpMmhg),
      'diastolicBpMmhg': serializer.toJson<int?>(diastolicBpMmhg),
      'weightKg': serializer.toJson<double?>(weightKg),
      'temperatureC': serializer.toJson<double?>(temperatureC),
      'pulseBpm': serializer.toJson<int?>(pulseBpm),
      'bloodSugarValue': serializer.toJson<double?>(bloodSugarValue),
      'bloodSugarUnit': serializer.toJson<String?>(bloodSugarUnit),
      'bloodSugarMeasuredOn': serializer.toJson<String?>(bloodSugarMeasuredOn),
      'bloodSugarSource': serializer.toJson<String?>(bloodSugarSource),
      'bloodSugarFasting': serializer.toJson<bool?>(bloodSugarFasting),
      'fetalMovement': serializer.toJson<String?>(fetalMovement),
      'swelling': serializer.toJson<bool>(swelling),
      'bleeding': serializer.toJson<bool>(bleeding),
      'fever': serializer.toJson<bool>(fever),
      'anaemiaSigns': serializer.toJson<String>(anaemiaSigns),
      'urineSymptoms': serializer.toJson<bool>(urineSymptoms),
      'convulsions': serializer.toJson<bool?>(convulsions),
      'severeHeadache': serializer.toJson<bool?>(severeHeadache),
      'blurredVision': serializer.toJson<bool?>(blurredVision),
      'severeAbdominalPain': serializer.toJson<bool?>(severeAbdominalPain),
      'fastBreathing': serializer.toJson<bool?>(fastBreathing),
      'feverWithWeakness': serializer.toJson<bool?>(feverWithWeakness),
      'conflictId': serializer.toJson<String?>(conflictId),
    };
  }

  LocalVisit copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    String? pregnancyId,
    DateTime? visitedAt,
    Value<int?> systolicBpMmhg = const Value.absent(),
    Value<int?> diastolicBpMmhg = const Value.absent(),
    Value<double?> weightKg = const Value.absent(),
    Value<double?> temperatureC = const Value.absent(),
    Value<int?> pulseBpm = const Value.absent(),
    Value<double?> bloodSugarValue = const Value.absent(),
    Value<String?> bloodSugarUnit = const Value.absent(),
    Value<String?> bloodSugarMeasuredOn = const Value.absent(),
    Value<String?> bloodSugarSource = const Value.absent(),
    Value<bool?> bloodSugarFasting = const Value.absent(),
    Value<String?> fetalMovement = const Value.absent(),
    bool? swelling,
    bool? bleeding,
    bool? fever,
    String? anaemiaSigns,
    bool? urineSymptoms,
    Value<bool?> convulsions = const Value.absent(),
    Value<bool?> severeHeadache = const Value.absent(),
    Value<bool?> blurredVision = const Value.absent(),
    Value<bool?> severeAbdominalPain = const Value.absent(),
    Value<bool?> fastBreathing = const Value.absent(),
    Value<bool?> feverWithWeakness = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
  }) => LocalVisit(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    pregnancyId: pregnancyId ?? this.pregnancyId,
    visitedAt: visitedAt ?? this.visitedAt,
    systolicBpMmhg: systolicBpMmhg.present
        ? systolicBpMmhg.value
        : this.systolicBpMmhg,
    diastolicBpMmhg: diastolicBpMmhg.present
        ? diastolicBpMmhg.value
        : this.diastolicBpMmhg,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    temperatureC: temperatureC.present ? temperatureC.value : this.temperatureC,
    pulseBpm: pulseBpm.present ? pulseBpm.value : this.pulseBpm,
    bloodSugarValue: bloodSugarValue.present
        ? bloodSugarValue.value
        : this.bloodSugarValue,
    bloodSugarUnit: bloodSugarUnit.present
        ? bloodSugarUnit.value
        : this.bloodSugarUnit,
    bloodSugarMeasuredOn: bloodSugarMeasuredOn.present
        ? bloodSugarMeasuredOn.value
        : this.bloodSugarMeasuredOn,
    bloodSugarSource: bloodSugarSource.present
        ? bloodSugarSource.value
        : this.bloodSugarSource,
    bloodSugarFasting: bloodSugarFasting.present
        ? bloodSugarFasting.value
        : this.bloodSugarFasting,
    fetalMovement: fetalMovement.present
        ? fetalMovement.value
        : this.fetalMovement,
    swelling: swelling ?? this.swelling,
    bleeding: bleeding ?? this.bleeding,
    fever: fever ?? this.fever,
    anaemiaSigns: anaemiaSigns ?? this.anaemiaSigns,
    urineSymptoms: urineSymptoms ?? this.urineSymptoms,
    convulsions: convulsions.present ? convulsions.value : this.convulsions,
    severeHeadache: severeHeadache.present
        ? severeHeadache.value
        : this.severeHeadache,
    blurredVision: blurredVision.present
        ? blurredVision.value
        : this.blurredVision,
    severeAbdominalPain: severeAbdominalPain.present
        ? severeAbdominalPain.value
        : this.severeAbdominalPain,
    fastBreathing: fastBreathing.present
        ? fastBreathing.value
        : this.fastBreathing,
    feverWithWeakness: feverWithWeakness.present
        ? feverWithWeakness.value
        : this.feverWithWeakness,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
  );
  LocalVisit copyWithCompanion(VisitsCompanion data) {
    return LocalVisit(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      pregnancyId: data.pregnancyId.present
          ? data.pregnancyId.value
          : this.pregnancyId,
      visitedAt: data.visitedAt.present ? data.visitedAt.value : this.visitedAt,
      systolicBpMmhg: data.systolicBpMmhg.present
          ? data.systolicBpMmhg.value
          : this.systolicBpMmhg,
      diastolicBpMmhg: data.diastolicBpMmhg.present
          ? data.diastolicBpMmhg.value
          : this.diastolicBpMmhg,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      temperatureC: data.temperatureC.present
          ? data.temperatureC.value
          : this.temperatureC,
      pulseBpm: data.pulseBpm.present ? data.pulseBpm.value : this.pulseBpm,
      bloodSugarValue: data.bloodSugarValue.present
          ? data.bloodSugarValue.value
          : this.bloodSugarValue,
      bloodSugarUnit: data.bloodSugarUnit.present
          ? data.bloodSugarUnit.value
          : this.bloodSugarUnit,
      bloodSugarMeasuredOn: data.bloodSugarMeasuredOn.present
          ? data.bloodSugarMeasuredOn.value
          : this.bloodSugarMeasuredOn,
      bloodSugarSource: data.bloodSugarSource.present
          ? data.bloodSugarSource.value
          : this.bloodSugarSource,
      bloodSugarFasting: data.bloodSugarFasting.present
          ? data.bloodSugarFasting.value
          : this.bloodSugarFasting,
      fetalMovement: data.fetalMovement.present
          ? data.fetalMovement.value
          : this.fetalMovement,
      swelling: data.swelling.present ? data.swelling.value : this.swelling,
      bleeding: data.bleeding.present ? data.bleeding.value : this.bleeding,
      fever: data.fever.present ? data.fever.value : this.fever,
      anaemiaSigns: data.anaemiaSigns.present
          ? data.anaemiaSigns.value
          : this.anaemiaSigns,
      urineSymptoms: data.urineSymptoms.present
          ? data.urineSymptoms.value
          : this.urineSymptoms,
      convulsions: data.convulsions.present
          ? data.convulsions.value
          : this.convulsions,
      severeHeadache: data.severeHeadache.present
          ? data.severeHeadache.value
          : this.severeHeadache,
      blurredVision: data.blurredVision.present
          ? data.blurredVision.value
          : this.blurredVision,
      severeAbdominalPain: data.severeAbdominalPain.present
          ? data.severeAbdominalPain.value
          : this.severeAbdominalPain,
      fastBreathing: data.fastBreathing.present
          ? data.fastBreathing.value
          : this.fastBreathing,
      feverWithWeakness: data.feverWithWeakness.present
          ? data.feverWithWeakness.value
          : this.feverWithWeakness,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalVisit(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('visitedAt: $visitedAt, ')
          ..write('systolicBpMmhg: $systolicBpMmhg, ')
          ..write('diastolicBpMmhg: $diastolicBpMmhg, ')
          ..write('weightKg: $weightKg, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('pulseBpm: $pulseBpm, ')
          ..write('bloodSugarValue: $bloodSugarValue, ')
          ..write('bloodSugarUnit: $bloodSugarUnit, ')
          ..write('bloodSugarMeasuredOn: $bloodSugarMeasuredOn, ')
          ..write('bloodSugarSource: $bloodSugarSource, ')
          ..write('bloodSugarFasting: $bloodSugarFasting, ')
          ..write('fetalMovement: $fetalMovement, ')
          ..write('swelling: $swelling, ')
          ..write('bleeding: $bleeding, ')
          ..write('fever: $fever, ')
          ..write('anaemiaSigns: $anaemiaSigns, ')
          ..write('urineSymptoms: $urineSymptoms, ')
          ..write('convulsions: $convulsions, ')
          ..write('severeHeadache: $severeHeadache, ')
          ..write('blurredVision: $blurredVision, ')
          ..write('severeAbdominalPain: $severeAbdominalPain, ')
          ..write('fastBreathing: $fastBreathing, ')
          ..write('feverWithWeakness: $feverWithWeakness, ')
          ..write('conflictId: $conflictId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    pregnancyId,
    visitedAt,
    systolicBpMmhg,
    diastolicBpMmhg,
    weightKg,
    temperatureC,
    pulseBpm,
    bloodSugarValue,
    bloodSugarUnit,
    bloodSugarMeasuredOn,
    bloodSugarSource,
    bloodSugarFasting,
    fetalMovement,
    swelling,
    bleeding,
    fever,
    anaemiaSigns,
    urineSymptoms,
    convulsions,
    severeHeadache,
    blurredVision,
    severeAbdominalPain,
    fastBreathing,
    feverWithWeakness,
    conflictId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalVisit &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.pregnancyId == this.pregnancyId &&
          other.visitedAt == this.visitedAt &&
          other.systolicBpMmhg == this.systolicBpMmhg &&
          other.diastolicBpMmhg == this.diastolicBpMmhg &&
          other.weightKg == this.weightKg &&
          other.temperatureC == this.temperatureC &&
          other.pulseBpm == this.pulseBpm &&
          other.bloodSugarValue == this.bloodSugarValue &&
          other.bloodSugarUnit == this.bloodSugarUnit &&
          other.bloodSugarMeasuredOn == this.bloodSugarMeasuredOn &&
          other.bloodSugarSource == this.bloodSugarSource &&
          other.bloodSugarFasting == this.bloodSugarFasting &&
          other.fetalMovement == this.fetalMovement &&
          other.swelling == this.swelling &&
          other.bleeding == this.bleeding &&
          other.fever == this.fever &&
          other.anaemiaSigns == this.anaemiaSigns &&
          other.urineSymptoms == this.urineSymptoms &&
          other.convulsions == this.convulsions &&
          other.severeHeadache == this.severeHeadache &&
          other.blurredVision == this.blurredVision &&
          other.severeAbdominalPain == this.severeAbdominalPain &&
          other.fastBreathing == this.fastBreathing &&
          other.feverWithWeakness == this.feverWithWeakness &&
          other.conflictId == this.conflictId);
}

class VisitsCompanion extends UpdateCompanion<LocalVisit> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String> pregnancyId;
  final Value<DateTime> visitedAt;
  final Value<int?> systolicBpMmhg;
  final Value<int?> diastolicBpMmhg;
  final Value<double?> weightKg;
  final Value<double?> temperatureC;
  final Value<int?> pulseBpm;
  final Value<double?> bloodSugarValue;
  final Value<String?> bloodSugarUnit;
  final Value<String?> bloodSugarMeasuredOn;
  final Value<String?> bloodSugarSource;
  final Value<bool?> bloodSugarFasting;
  final Value<String?> fetalMovement;
  final Value<bool> swelling;
  final Value<bool> bleeding;
  final Value<bool> fever;
  final Value<String> anaemiaSigns;
  final Value<bool> urineSymptoms;
  final Value<bool?> convulsions;
  final Value<bool?> severeHeadache;
  final Value<bool?> blurredVision;
  final Value<bool?> severeAbdominalPain;
  final Value<bool?> fastBreathing;
  final Value<bool?> feverWithWeakness;
  final Value<String?> conflictId;
  final Value<int> rowid;
  const VisitsCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.pregnancyId = const Value.absent(),
    this.visitedAt = const Value.absent(),
    this.systolicBpMmhg = const Value.absent(),
    this.diastolicBpMmhg = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.pulseBpm = const Value.absent(),
    this.bloodSugarValue = const Value.absent(),
    this.bloodSugarUnit = const Value.absent(),
    this.bloodSugarMeasuredOn = const Value.absent(),
    this.bloodSugarSource = const Value.absent(),
    this.bloodSugarFasting = const Value.absent(),
    this.fetalMovement = const Value.absent(),
    this.swelling = const Value.absent(),
    this.bleeding = const Value.absent(),
    this.fever = const Value.absent(),
    this.anaemiaSigns = const Value.absent(),
    this.urineSymptoms = const Value.absent(),
    this.convulsions = const Value.absent(),
    this.severeHeadache = const Value.absent(),
    this.blurredVision = const Value.absent(),
    this.severeAbdominalPain = const Value.absent(),
    this.fastBreathing = const Value.absent(),
    this.feverWithWeakness = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitsCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    required String pregnancyId,
    required DateTime visitedAt,
    this.systolicBpMmhg = const Value.absent(),
    this.diastolicBpMmhg = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.pulseBpm = const Value.absent(),
    this.bloodSugarValue = const Value.absent(),
    this.bloodSugarUnit = const Value.absent(),
    this.bloodSugarMeasuredOn = const Value.absent(),
    this.bloodSugarSource = const Value.absent(),
    this.bloodSugarFasting = const Value.absent(),
    this.fetalMovement = const Value.absent(),
    this.swelling = const Value.absent(),
    this.bleeding = const Value.absent(),
    this.fever = const Value.absent(),
    this.anaemiaSigns = const Value.absent(),
    this.urineSymptoms = const Value.absent(),
    this.convulsions = const Value.absent(),
    this.severeHeadache = const Value.absent(),
    this.blurredVision = const Value.absent(),
    this.severeAbdominalPain = const Value.absent(),
    this.fastBreathing = const Value.absent(),
    this.feverWithWeakness = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       pregnancyId = Value(pregnancyId),
       visitedAt = Value(visitedAt);
  static Insertable<LocalVisit> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? pregnancyId,
    Expression<DateTime>? visitedAt,
    Expression<int>? systolicBpMmhg,
    Expression<int>? diastolicBpMmhg,
    Expression<double>? weightKg,
    Expression<double>? temperatureC,
    Expression<int>? pulseBpm,
    Expression<double>? bloodSugarValue,
    Expression<String>? bloodSugarUnit,
    Expression<String>? bloodSugarMeasuredOn,
    Expression<String>? bloodSugarSource,
    Expression<bool>? bloodSugarFasting,
    Expression<String>? fetalMovement,
    Expression<bool>? swelling,
    Expression<bool>? bleeding,
    Expression<bool>? fever,
    Expression<String>? anaemiaSigns,
    Expression<bool>? urineSymptoms,
    Expression<bool>? convulsions,
    Expression<bool>? severeHeadache,
    Expression<bool>? blurredVision,
    Expression<bool>? severeAbdominalPain,
    Expression<bool>? fastBreathing,
    Expression<bool>? feverWithWeakness,
    Expression<String>? conflictId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (pregnancyId != null) 'pregnancy_id': pregnancyId,
      if (visitedAt != null) 'visited_at': visitedAt,
      if (systolicBpMmhg != null) 'systolic_bp_mmhg': systolicBpMmhg,
      if (diastolicBpMmhg != null) 'diastolic_bp_mmhg': diastolicBpMmhg,
      if (weightKg != null) 'weight_kg': weightKg,
      if (temperatureC != null) 'temperature_c': temperatureC,
      if (pulseBpm != null) 'pulse_bpm': pulseBpm,
      if (bloodSugarValue != null) 'blood_sugar_value': bloodSugarValue,
      if (bloodSugarUnit != null) 'blood_sugar_unit': bloodSugarUnit,
      if (bloodSugarMeasuredOn != null)
        'blood_sugar_measured_on': bloodSugarMeasuredOn,
      if (bloodSugarSource != null) 'blood_sugar_source': bloodSugarSource,
      if (bloodSugarFasting != null) 'blood_sugar_fasting': bloodSugarFasting,
      if (fetalMovement != null) 'fetal_movement': fetalMovement,
      if (swelling != null) 'swelling': swelling,
      if (bleeding != null) 'bleeding': bleeding,
      if (fever != null) 'fever': fever,
      if (anaemiaSigns != null) 'anaemia_signs': anaemiaSigns,
      if (urineSymptoms != null) 'urine_symptoms': urineSymptoms,
      if (convulsions != null) 'convulsions': convulsions,
      if (severeHeadache != null) 'severe_headache': severeHeadache,
      if (blurredVision != null) 'blurred_vision': blurredVision,
      if (severeAbdominalPain != null)
        'severe_abdominal_pain': severeAbdominalPain,
      if (fastBreathing != null) 'fast_breathing': fastBreathing,
      if (feverWithWeakness != null) 'fever_with_weakness': feverWithWeakness,
      if (conflictId != null) 'conflict_id': conflictId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitsCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String>? pregnancyId,
    Value<DateTime>? visitedAt,
    Value<int?>? systolicBpMmhg,
    Value<int?>? diastolicBpMmhg,
    Value<double?>? weightKg,
    Value<double?>? temperatureC,
    Value<int?>? pulseBpm,
    Value<double?>? bloodSugarValue,
    Value<String?>? bloodSugarUnit,
    Value<String?>? bloodSugarMeasuredOn,
    Value<String?>? bloodSugarSource,
    Value<bool?>? bloodSugarFasting,
    Value<String?>? fetalMovement,
    Value<bool>? swelling,
    Value<bool>? bleeding,
    Value<bool>? fever,
    Value<String>? anaemiaSigns,
    Value<bool>? urineSymptoms,
    Value<bool?>? convulsions,
    Value<bool?>? severeHeadache,
    Value<bool?>? blurredVision,
    Value<bool?>? severeAbdominalPain,
    Value<bool?>? fastBreathing,
    Value<bool?>? feverWithWeakness,
    Value<String?>? conflictId,
    Value<int>? rowid,
  }) {
    return VisitsCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      pregnancyId: pregnancyId ?? this.pregnancyId,
      visitedAt: visitedAt ?? this.visitedAt,
      systolicBpMmhg: systolicBpMmhg ?? this.systolicBpMmhg,
      diastolicBpMmhg: diastolicBpMmhg ?? this.diastolicBpMmhg,
      weightKg: weightKg ?? this.weightKg,
      temperatureC: temperatureC ?? this.temperatureC,
      pulseBpm: pulseBpm ?? this.pulseBpm,
      bloodSugarValue: bloodSugarValue ?? this.bloodSugarValue,
      bloodSugarUnit: bloodSugarUnit ?? this.bloodSugarUnit,
      bloodSugarMeasuredOn: bloodSugarMeasuredOn ?? this.bloodSugarMeasuredOn,
      bloodSugarSource: bloodSugarSource ?? this.bloodSugarSource,
      bloodSugarFasting: bloodSugarFasting ?? this.bloodSugarFasting,
      fetalMovement: fetalMovement ?? this.fetalMovement,
      swelling: swelling ?? this.swelling,
      bleeding: bleeding ?? this.bleeding,
      fever: fever ?? this.fever,
      anaemiaSigns: anaemiaSigns ?? this.anaemiaSigns,
      urineSymptoms: urineSymptoms ?? this.urineSymptoms,
      convulsions: convulsions ?? this.convulsions,
      severeHeadache: severeHeadache ?? this.severeHeadache,
      blurredVision: blurredVision ?? this.blurredVision,
      severeAbdominalPain: severeAbdominalPain ?? this.severeAbdominalPain,
      fastBreathing: fastBreathing ?? this.fastBreathing,
      feverWithWeakness: feverWithWeakness ?? this.feverWithWeakness,
      conflictId: conflictId ?? this.conflictId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (pregnancyId.present) {
      map['pregnancy_id'] = Variable<String>(pregnancyId.value);
    }
    if (visitedAt.present) {
      map['visited_at'] = Variable<DateTime>(visitedAt.value);
    }
    if (systolicBpMmhg.present) {
      map['systolic_bp_mmhg'] = Variable<int>(systolicBpMmhg.value);
    }
    if (diastolicBpMmhg.present) {
      map['diastolic_bp_mmhg'] = Variable<int>(diastolicBpMmhg.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (temperatureC.present) {
      map['temperature_c'] = Variable<double>(temperatureC.value);
    }
    if (pulseBpm.present) {
      map['pulse_bpm'] = Variable<int>(pulseBpm.value);
    }
    if (bloodSugarValue.present) {
      map['blood_sugar_value'] = Variable<double>(bloodSugarValue.value);
    }
    if (bloodSugarUnit.present) {
      map['blood_sugar_unit'] = Variable<String>(bloodSugarUnit.value);
    }
    if (bloodSugarMeasuredOn.present) {
      map['blood_sugar_measured_on'] = Variable<String>(
        bloodSugarMeasuredOn.value,
      );
    }
    if (bloodSugarSource.present) {
      map['blood_sugar_source'] = Variable<String>(bloodSugarSource.value);
    }
    if (bloodSugarFasting.present) {
      map['blood_sugar_fasting'] = Variable<bool>(bloodSugarFasting.value);
    }
    if (fetalMovement.present) {
      map['fetal_movement'] = Variable<String>(fetalMovement.value);
    }
    if (swelling.present) {
      map['swelling'] = Variable<bool>(swelling.value);
    }
    if (bleeding.present) {
      map['bleeding'] = Variable<bool>(bleeding.value);
    }
    if (fever.present) {
      map['fever'] = Variable<bool>(fever.value);
    }
    if (anaemiaSigns.present) {
      map['anaemia_signs'] = Variable<String>(anaemiaSigns.value);
    }
    if (urineSymptoms.present) {
      map['urine_symptoms'] = Variable<bool>(urineSymptoms.value);
    }
    if (convulsions.present) {
      map['convulsions'] = Variable<bool>(convulsions.value);
    }
    if (severeHeadache.present) {
      map['severe_headache'] = Variable<bool>(severeHeadache.value);
    }
    if (blurredVision.present) {
      map['blurred_vision'] = Variable<bool>(blurredVision.value);
    }
    if (severeAbdominalPain.present) {
      map['severe_abdominal_pain'] = Variable<bool>(severeAbdominalPain.value);
    }
    if (fastBreathing.present) {
      map['fast_breathing'] = Variable<bool>(fastBreathing.value);
    }
    if (feverWithWeakness.present) {
      map['fever_with_weakness'] = Variable<bool>(feverWithWeakness.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitsCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('visitedAt: $visitedAt, ')
          ..write('systolicBpMmhg: $systolicBpMmhg, ')
          ..write('diastolicBpMmhg: $diastolicBpMmhg, ')
          ..write('weightKg: $weightKg, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('pulseBpm: $pulseBpm, ')
          ..write('bloodSugarValue: $bloodSugarValue, ')
          ..write('bloodSugarUnit: $bloodSugarUnit, ')
          ..write('bloodSugarMeasuredOn: $bloodSugarMeasuredOn, ')
          ..write('bloodSugarSource: $bloodSugarSource, ')
          ..write('bloodSugarFasting: $bloodSugarFasting, ')
          ..write('fetalMovement: $fetalMovement, ')
          ..write('swelling: $swelling, ')
          ..write('bleeding: $bleeding, ')
          ..write('fever: $fever, ')
          ..write('anaemiaSigns: $anaemiaSigns, ')
          ..write('urineSymptoms: $urineSymptoms, ')
          ..write('convulsions: $convulsions, ')
          ..write('severeHeadache: $severeHeadache, ')
          ..write('blurredVision: $blurredVision, ')
          ..write('severeAbdominalPain: $severeAbdominalPain, ')
          ..write('fastBreathing: $fastBreathing, ')
          ..write('feverWithWeakness: $feverWithWeakness, ')
          ..write('conflictId: $conflictId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RiskAssessmentsTable extends RiskAssessments
    with TableInfo<$RiskAssessmentsTable, LocalRiskAssessment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RiskAssessmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pregnancyIdMeta = const VerificationMeta(
    'pregnancyId',
  );
  @override
  late final GeneratedColumn<String> pregnancyId = GeneratedColumn<String>(
    'pregnancy_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelLevelMeta = const VerificationMeta(
    'modelLevel',
  );
  @override
  late final GeneratedColumn<String> modelLevel = GeneratedColumn<String>(
    'model_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelProbabilitiesMeta =
      const VerificationMeta('modelProbabilities');
  @override
  late final GeneratedColumn<String> modelProbabilities =
      GeneratedColumn<String>(
        'model_probabilities',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _modelVersionMeta = const VerificationMeta(
    'modelVersion',
  );
  @override
  late final GeneratedColumn<String> modelVersion = GeneratedColumn<String>(
    'model_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inputSetMeta = const VerificationMeta(
    'inputSet',
  );
  @override
  late final GeneratedColumn<String> inputSet = GeneratedColumn<String>(
    'input_set',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleResultMeta = const VerificationMeta(
    'ruleResult',
  );
  @override
  late final GeneratedColumn<String> ruleResult = GeneratedColumn<String>(
    'rule_result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggeredRulesMeta = const VerificationMeta(
    'triggeredRules',
  );
  @override
  late final GeneratedColumn<String> triggeredRules = GeneratedColumn<String>(
    'triggered_rules',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulesVersionMeta = const VerificationMeta(
    'rulesVersion',
  );
  @override
  late final GeneratedColumn<String> rulesVersion = GeneratedColumn<String>(
    'rules_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finalLevelMeta = const VerificationMeta(
    'finalLevel',
  );
  @override
  late final GeneratedColumn<String> finalLevel = GeneratedColumn<String>(
    'final_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEmergencyMeta = const VerificationMeta(
    'isEmergency',
  );
  @override
  late final GeneratedColumn<bool> isEmergency = GeneratedColumn<bool>(
    'is_emergency',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_emergency" IN (0, 1))',
    ),
  );
  static const VerificationMeta _explanationKeyMeta = const VerificationMeta(
    'explanationKey',
  );
  @override
  late final GeneratedColumn<String> explanationKey = GeneratedColumn<String>(
    'explanation_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    visitId,
    pregnancyId,
    modelLevel,
    modelProbabilities,
    modelVersion,
    inputSet,
    ruleResult,
    triggeredRules,
    rulesVersion,
    finalLevel,
    isEmergency,
    explanationKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'risk_assessments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRiskAssessment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('pregnancy_id')) {
      context.handle(
        _pregnancyIdMeta,
        pregnancyId.isAcceptableOrUnknown(
          data['pregnancy_id']!,
          _pregnancyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pregnancyIdMeta);
    }
    if (data.containsKey('model_level')) {
      context.handle(
        _modelLevelMeta,
        modelLevel.isAcceptableOrUnknown(data['model_level']!, _modelLevelMeta),
      );
    }
    if (data.containsKey('model_probabilities')) {
      context.handle(
        _modelProbabilitiesMeta,
        modelProbabilities.isAcceptableOrUnknown(
          data['model_probabilities']!,
          _modelProbabilitiesMeta,
        ),
      );
    }
    if (data.containsKey('model_version')) {
      context.handle(
        _modelVersionMeta,
        modelVersion.isAcceptableOrUnknown(
          data['model_version']!,
          _modelVersionMeta,
        ),
      );
    }
    if (data.containsKey('input_set')) {
      context.handle(
        _inputSetMeta,
        inputSet.isAcceptableOrUnknown(data['input_set']!, _inputSetMeta),
      );
    }
    if (data.containsKey('rule_result')) {
      context.handle(
        _ruleResultMeta,
        ruleResult.isAcceptableOrUnknown(data['rule_result']!, _ruleResultMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleResultMeta);
    }
    if (data.containsKey('triggered_rules')) {
      context.handle(
        _triggeredRulesMeta,
        triggeredRules.isAcceptableOrUnknown(
          data['triggered_rules']!,
          _triggeredRulesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggeredRulesMeta);
    }
    if (data.containsKey('rules_version')) {
      context.handle(
        _rulesVersionMeta,
        rulesVersion.isAcceptableOrUnknown(
          data['rules_version']!,
          _rulesVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rulesVersionMeta);
    }
    if (data.containsKey('final_level')) {
      context.handle(
        _finalLevelMeta,
        finalLevel.isAcceptableOrUnknown(data['final_level']!, _finalLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_finalLevelMeta);
    }
    if (data.containsKey('is_emergency')) {
      context.handle(
        _isEmergencyMeta,
        isEmergency.isAcceptableOrUnknown(
          data['is_emergency']!,
          _isEmergencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isEmergencyMeta);
    }
    if (data.containsKey('explanation_key')) {
      context.handle(
        _explanationKeyMeta,
        explanationKey.isAcceptableOrUnknown(
          data['explanation_key']!,
          _explanationKeyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRiskAssessment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRiskAssessment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      pregnancyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pregnancy_id'],
      )!,
      modelLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_level'],
      ),
      modelProbabilities: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_probabilities'],
      ),
      modelVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_version'],
      ),
      inputSet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_set'],
      ),
      ruleResult: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_result'],
      )!,
      triggeredRules: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}triggered_rules'],
      )!,
      rulesVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rules_version'],
      )!,
      finalLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}final_level'],
      )!,
      isEmergency: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_emergency'],
      )!,
      explanationKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_key'],
      ),
    );
  }

  @override
  $RiskAssessmentsTable createAlias(String alias) {
    return $RiskAssessmentsTable(attachedDatabase, alias);
  }
}

class LocalRiskAssessment extends DataClass
    implements Insertable<LocalRiskAssessment> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;
  final String visitId;
  final String pregnancyId;

  /// low, mid or high.
  final String? modelLevel;

  /// JSON: the probability of low, mid and high.
  final String? modelProbabilities;
  final String? modelVersion;

  /// five_feature or six_feature.
  final String? inputSet;

  /// none, yellow or emergency.
  final String ruleResult;

  /// JSON: the IDs of the rules that fired.
  final String triggeredRules;
  final String rulesVersion;

  /// green, yellow or red: the higher of the model and the rules.
  final String finalLevel;
  final bool isEmergency;

  /// The phrase of the explanation lookup, when the model set the level (M4 FE-2).
  final String? explanationKey;
  const LocalRiskAssessment({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    required this.visitId,
    required this.pregnancyId,
    this.modelLevel,
    this.modelProbabilities,
    this.modelVersion,
    this.inputSet,
    required this.ruleResult,
    required this.triggeredRules,
    required this.rulesVersion,
    required this.finalLevel,
    required this.isEmergency,
    this.explanationKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    map['visit_id'] = Variable<String>(visitId);
    map['pregnancy_id'] = Variable<String>(pregnancyId);
    if (!nullToAbsent || modelLevel != null) {
      map['model_level'] = Variable<String>(modelLevel);
    }
    if (!nullToAbsent || modelProbabilities != null) {
      map['model_probabilities'] = Variable<String>(modelProbabilities);
    }
    if (!nullToAbsent || modelVersion != null) {
      map['model_version'] = Variable<String>(modelVersion);
    }
    if (!nullToAbsent || inputSet != null) {
      map['input_set'] = Variable<String>(inputSet);
    }
    map['rule_result'] = Variable<String>(ruleResult);
    map['triggered_rules'] = Variable<String>(triggeredRules);
    map['rules_version'] = Variable<String>(rulesVersion);
    map['final_level'] = Variable<String>(finalLevel);
    map['is_emergency'] = Variable<bool>(isEmergency);
    if (!nullToAbsent || explanationKey != null) {
      map['explanation_key'] = Variable<String>(explanationKey);
    }
    return map;
  }

  RiskAssessmentsCompanion toCompanion(bool nullToAbsent) {
    return RiskAssessmentsCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      visitId: Value(visitId),
      pregnancyId: Value(pregnancyId),
      modelLevel: modelLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(modelLevel),
      modelProbabilities: modelProbabilities == null && nullToAbsent
          ? const Value.absent()
          : Value(modelProbabilities),
      modelVersion: modelVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(modelVersion),
      inputSet: inputSet == null && nullToAbsent
          ? const Value.absent()
          : Value(inputSet),
      ruleResult: Value(ruleResult),
      triggeredRules: Value(triggeredRules),
      rulesVersion: Value(rulesVersion),
      finalLevel: Value(finalLevel),
      isEmergency: Value(isEmergency),
      explanationKey: explanationKey == null && nullToAbsent
          ? const Value.absent()
          : Value(explanationKey),
    );
  }

  factory LocalRiskAssessment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRiskAssessment(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      visitId: serializer.fromJson<String>(json['visitId']),
      pregnancyId: serializer.fromJson<String>(json['pregnancyId']),
      modelLevel: serializer.fromJson<String?>(json['modelLevel']),
      modelProbabilities: serializer.fromJson<String?>(
        json['modelProbabilities'],
      ),
      modelVersion: serializer.fromJson<String?>(json['modelVersion']),
      inputSet: serializer.fromJson<String?>(json['inputSet']),
      ruleResult: serializer.fromJson<String>(json['ruleResult']),
      triggeredRules: serializer.fromJson<String>(json['triggeredRules']),
      rulesVersion: serializer.fromJson<String>(json['rulesVersion']),
      finalLevel: serializer.fromJson<String>(json['finalLevel']),
      isEmergency: serializer.fromJson<bool>(json['isEmergency']),
      explanationKey: serializer.fromJson<String?>(json['explanationKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'visitId': serializer.toJson<String>(visitId),
      'pregnancyId': serializer.toJson<String>(pregnancyId),
      'modelLevel': serializer.toJson<String?>(modelLevel),
      'modelProbabilities': serializer.toJson<String?>(modelProbabilities),
      'modelVersion': serializer.toJson<String?>(modelVersion),
      'inputSet': serializer.toJson<String?>(inputSet),
      'ruleResult': serializer.toJson<String>(ruleResult),
      'triggeredRules': serializer.toJson<String>(triggeredRules),
      'rulesVersion': serializer.toJson<String>(rulesVersion),
      'finalLevel': serializer.toJson<String>(finalLevel),
      'isEmergency': serializer.toJson<bool>(isEmergency),
      'explanationKey': serializer.toJson<String?>(explanationKey),
    };
  }

  LocalRiskAssessment copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    String? visitId,
    String? pregnancyId,
    Value<String?> modelLevel = const Value.absent(),
    Value<String?> modelProbabilities = const Value.absent(),
    Value<String?> modelVersion = const Value.absent(),
    Value<String?> inputSet = const Value.absent(),
    String? ruleResult,
    String? triggeredRules,
    String? rulesVersion,
    String? finalLevel,
    bool? isEmergency,
    Value<String?> explanationKey = const Value.absent(),
  }) => LocalRiskAssessment(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    visitId: visitId ?? this.visitId,
    pregnancyId: pregnancyId ?? this.pregnancyId,
    modelLevel: modelLevel.present ? modelLevel.value : this.modelLevel,
    modelProbabilities: modelProbabilities.present
        ? modelProbabilities.value
        : this.modelProbabilities,
    modelVersion: modelVersion.present ? modelVersion.value : this.modelVersion,
    inputSet: inputSet.present ? inputSet.value : this.inputSet,
    ruleResult: ruleResult ?? this.ruleResult,
    triggeredRules: triggeredRules ?? this.triggeredRules,
    rulesVersion: rulesVersion ?? this.rulesVersion,
    finalLevel: finalLevel ?? this.finalLevel,
    isEmergency: isEmergency ?? this.isEmergency,
    explanationKey: explanationKey.present
        ? explanationKey.value
        : this.explanationKey,
  );
  LocalRiskAssessment copyWithCompanion(RiskAssessmentsCompanion data) {
    return LocalRiskAssessment(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      pregnancyId: data.pregnancyId.present
          ? data.pregnancyId.value
          : this.pregnancyId,
      modelLevel: data.modelLevel.present
          ? data.modelLevel.value
          : this.modelLevel,
      modelProbabilities: data.modelProbabilities.present
          ? data.modelProbabilities.value
          : this.modelProbabilities,
      modelVersion: data.modelVersion.present
          ? data.modelVersion.value
          : this.modelVersion,
      inputSet: data.inputSet.present ? data.inputSet.value : this.inputSet,
      ruleResult: data.ruleResult.present
          ? data.ruleResult.value
          : this.ruleResult,
      triggeredRules: data.triggeredRules.present
          ? data.triggeredRules.value
          : this.triggeredRules,
      rulesVersion: data.rulesVersion.present
          ? data.rulesVersion.value
          : this.rulesVersion,
      finalLevel: data.finalLevel.present
          ? data.finalLevel.value
          : this.finalLevel,
      isEmergency: data.isEmergency.present
          ? data.isEmergency.value
          : this.isEmergency,
      explanationKey: data.explanationKey.present
          ? data.explanationKey.value
          : this.explanationKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRiskAssessment(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('visitId: $visitId, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('modelLevel: $modelLevel, ')
          ..write('modelProbabilities: $modelProbabilities, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('inputSet: $inputSet, ')
          ..write('ruleResult: $ruleResult, ')
          ..write('triggeredRules: $triggeredRules, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('finalLevel: $finalLevel, ')
          ..write('isEmergency: $isEmergency, ')
          ..write('explanationKey: $explanationKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    visitId,
    pregnancyId,
    modelLevel,
    modelProbabilities,
    modelVersion,
    inputSet,
    ruleResult,
    triggeredRules,
    rulesVersion,
    finalLevel,
    isEmergency,
    explanationKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRiskAssessment &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.visitId == this.visitId &&
          other.pregnancyId == this.pregnancyId &&
          other.modelLevel == this.modelLevel &&
          other.modelProbabilities == this.modelProbabilities &&
          other.modelVersion == this.modelVersion &&
          other.inputSet == this.inputSet &&
          other.ruleResult == this.ruleResult &&
          other.triggeredRules == this.triggeredRules &&
          other.rulesVersion == this.rulesVersion &&
          other.finalLevel == this.finalLevel &&
          other.isEmergency == this.isEmergency &&
          other.explanationKey == this.explanationKey);
}

class RiskAssessmentsCompanion extends UpdateCompanion<LocalRiskAssessment> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String> visitId;
  final Value<String> pregnancyId;
  final Value<String?> modelLevel;
  final Value<String?> modelProbabilities;
  final Value<String?> modelVersion;
  final Value<String?> inputSet;
  final Value<String> ruleResult;
  final Value<String> triggeredRules;
  final Value<String> rulesVersion;
  final Value<String> finalLevel;
  final Value<bool> isEmergency;
  final Value<String?> explanationKey;
  final Value<int> rowid;
  const RiskAssessmentsCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.pregnancyId = const Value.absent(),
    this.modelLevel = const Value.absent(),
    this.modelProbabilities = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.inputSet = const Value.absent(),
    this.ruleResult = const Value.absent(),
    this.triggeredRules = const Value.absent(),
    this.rulesVersion = const Value.absent(),
    this.finalLevel = const Value.absent(),
    this.isEmergency = const Value.absent(),
    this.explanationKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RiskAssessmentsCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    required String visitId,
    required String pregnancyId,
    this.modelLevel = const Value.absent(),
    this.modelProbabilities = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.inputSet = const Value.absent(),
    required String ruleResult,
    required String triggeredRules,
    required String rulesVersion,
    required String finalLevel,
    required bool isEmergency,
    this.explanationKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       visitId = Value(visitId),
       pregnancyId = Value(pregnancyId),
       ruleResult = Value(ruleResult),
       triggeredRules = Value(triggeredRules),
       rulesVersion = Value(rulesVersion),
       finalLevel = Value(finalLevel),
       isEmergency = Value(isEmergency);
  static Insertable<LocalRiskAssessment> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? visitId,
    Expression<String>? pregnancyId,
    Expression<String>? modelLevel,
    Expression<String>? modelProbabilities,
    Expression<String>? modelVersion,
    Expression<String>? inputSet,
    Expression<String>? ruleResult,
    Expression<String>? triggeredRules,
    Expression<String>? rulesVersion,
    Expression<String>? finalLevel,
    Expression<bool>? isEmergency,
    Expression<String>? explanationKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (visitId != null) 'visit_id': visitId,
      if (pregnancyId != null) 'pregnancy_id': pregnancyId,
      if (modelLevel != null) 'model_level': modelLevel,
      if (modelProbabilities != null) 'model_probabilities': modelProbabilities,
      if (modelVersion != null) 'model_version': modelVersion,
      if (inputSet != null) 'input_set': inputSet,
      if (ruleResult != null) 'rule_result': ruleResult,
      if (triggeredRules != null) 'triggered_rules': triggeredRules,
      if (rulesVersion != null) 'rules_version': rulesVersion,
      if (finalLevel != null) 'final_level': finalLevel,
      if (isEmergency != null) 'is_emergency': isEmergency,
      if (explanationKey != null) 'explanation_key': explanationKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RiskAssessmentsCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String>? visitId,
    Value<String>? pregnancyId,
    Value<String?>? modelLevel,
    Value<String?>? modelProbabilities,
    Value<String?>? modelVersion,
    Value<String?>? inputSet,
    Value<String>? ruleResult,
    Value<String>? triggeredRules,
    Value<String>? rulesVersion,
    Value<String>? finalLevel,
    Value<bool>? isEmergency,
    Value<String?>? explanationKey,
    Value<int>? rowid,
  }) {
    return RiskAssessmentsCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      visitId: visitId ?? this.visitId,
      pregnancyId: pregnancyId ?? this.pregnancyId,
      modelLevel: modelLevel ?? this.modelLevel,
      modelProbabilities: modelProbabilities ?? this.modelProbabilities,
      modelVersion: modelVersion ?? this.modelVersion,
      inputSet: inputSet ?? this.inputSet,
      ruleResult: ruleResult ?? this.ruleResult,
      triggeredRules: triggeredRules ?? this.triggeredRules,
      rulesVersion: rulesVersion ?? this.rulesVersion,
      finalLevel: finalLevel ?? this.finalLevel,
      isEmergency: isEmergency ?? this.isEmergency,
      explanationKey: explanationKey ?? this.explanationKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (pregnancyId.present) {
      map['pregnancy_id'] = Variable<String>(pregnancyId.value);
    }
    if (modelLevel.present) {
      map['model_level'] = Variable<String>(modelLevel.value);
    }
    if (modelProbabilities.present) {
      map['model_probabilities'] = Variable<String>(modelProbabilities.value);
    }
    if (modelVersion.present) {
      map['model_version'] = Variable<String>(modelVersion.value);
    }
    if (inputSet.present) {
      map['input_set'] = Variable<String>(inputSet.value);
    }
    if (ruleResult.present) {
      map['rule_result'] = Variable<String>(ruleResult.value);
    }
    if (triggeredRules.present) {
      map['triggered_rules'] = Variable<String>(triggeredRules.value);
    }
    if (rulesVersion.present) {
      map['rules_version'] = Variable<String>(rulesVersion.value);
    }
    if (finalLevel.present) {
      map['final_level'] = Variable<String>(finalLevel.value);
    }
    if (isEmergency.present) {
      map['is_emergency'] = Variable<bool>(isEmergency.value);
    }
    if (explanationKey.present) {
      map['explanation_key'] = Variable<String>(explanationKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RiskAssessmentsCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('visitId: $visitId, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('modelLevel: $modelLevel, ')
          ..write('modelProbabilities: $modelProbabilities, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('inputSet: $inputSet, ')
          ..write('ruleResult: $ruleResult, ')
          ..write('triggeredRules: $triggeredRules, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('finalLevel: $finalLevel, ')
          ..write('isEmergency: $isEmergency, ')
          ..write('explanationKey: $explanationKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RiskFlagsTable extends RiskFlags
    with TableInfo<$RiskFlagsTable, LocalRiskFlag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RiskFlagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _riskAssessmentIdMeta = const VerificationMeta(
    'riskAssessmentId',
  );
  @override
  late final GeneratedColumn<String> riskAssessmentId = GeneratedColumn<String>(
    'risk_assessment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthDocumentIdMeta = const VerificationMeta(
    'healthDocumentId',
  );
  @override
  late final GeneratedColumn<String> healthDocumentId = GeneratedColumn<String>(
    'health_document_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pregnancyIdMeta = const VerificationMeta(
    'pregnancyId',
  );
  @override
  late final GeneratedColumn<String> pregnancyId = GeneratedColumn<String>(
    'pregnancy_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flagTypeMeta = const VerificationMeta(
    'flagType',
  );
  @override
  late final GeneratedColumn<String> flagType = GeneratedColumn<String>(
    'flag_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flagKeyMeta = const VerificationMeta(
    'flagKey',
  );
  @override
  late final GeneratedColumn<String> flagKey = GeneratedColumn<String>(
    'flag_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulesVersionMeta = const VerificationMeta(
    'rulesVersion',
  );
  @override
  late final GeneratedColumn<String> rulesVersion = GeneratedColumn<String>(
    'rules_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    riskAssessmentId,
    visitId,
    healthDocumentId,
    pregnancyId,
    flagType,
    flagKey,
    rulesVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'risk_flags';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRiskFlag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('risk_assessment_id')) {
      context.handle(
        _riskAssessmentIdMeta,
        riskAssessmentId.isAcceptableOrUnknown(
          data['risk_assessment_id']!,
          _riskAssessmentIdMeta,
        ),
      );
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    }
    if (data.containsKey('health_document_id')) {
      context.handle(
        _healthDocumentIdMeta,
        healthDocumentId.isAcceptableOrUnknown(
          data['health_document_id']!,
          _healthDocumentIdMeta,
        ),
      );
    }
    if (data.containsKey('pregnancy_id')) {
      context.handle(
        _pregnancyIdMeta,
        pregnancyId.isAcceptableOrUnknown(
          data['pregnancy_id']!,
          _pregnancyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pregnancyIdMeta);
    }
    if (data.containsKey('flag_type')) {
      context.handle(
        _flagTypeMeta,
        flagType.isAcceptableOrUnknown(data['flag_type']!, _flagTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_flagTypeMeta);
    }
    if (data.containsKey('flag_key')) {
      context.handle(
        _flagKeyMeta,
        flagKey.isAcceptableOrUnknown(data['flag_key']!, _flagKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_flagKeyMeta);
    }
    if (data.containsKey('rules_version')) {
      context.handle(
        _rulesVersionMeta,
        rulesVersion.isAcceptableOrUnknown(
          data['rules_version']!,
          _rulesVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rulesVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRiskFlag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRiskFlag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      riskAssessmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}risk_assessment_id'],
      ),
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      ),
      healthDocumentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_document_id'],
      ),
      pregnancyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pregnancy_id'],
      )!,
      flagType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flag_type'],
      )!,
      flagKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flag_key'],
      )!,
      rulesVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rules_version'],
      )!,
    );
  }

  @override
  $RiskFlagsTable createAlias(String alias) {
    return $RiskFlagsTable(attachedDatabase, alias);
  }
}

class LocalRiskFlag extends DataClass implements Insertable<LocalRiskFlag> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;

  /// Null for the anaemia flag of a verified haemoglobin value, which belongs
  /// to [healthDocumentId] instead (M6 FE-2).
  final String? riskAssessmentId;
  final String? visitId;
  final String? healthDocumentId;
  final String pregnancyId;

  /// obstetric, anaemia or swelling.
  final String flagType;
  final String flagKey;
  final String rulesVersion;
  const LocalRiskFlag({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    this.riskAssessmentId,
    this.visitId,
    this.healthDocumentId,
    required this.pregnancyId,
    required this.flagType,
    required this.flagKey,
    required this.rulesVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    if (!nullToAbsent || riskAssessmentId != null) {
      map['risk_assessment_id'] = Variable<String>(riskAssessmentId);
    }
    if (!nullToAbsent || visitId != null) {
      map['visit_id'] = Variable<String>(visitId);
    }
    if (!nullToAbsent || healthDocumentId != null) {
      map['health_document_id'] = Variable<String>(healthDocumentId);
    }
    map['pregnancy_id'] = Variable<String>(pregnancyId);
    map['flag_type'] = Variable<String>(flagType);
    map['flag_key'] = Variable<String>(flagKey);
    map['rules_version'] = Variable<String>(rulesVersion);
    return map;
  }

  RiskFlagsCompanion toCompanion(bool nullToAbsent) {
    return RiskFlagsCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      riskAssessmentId: riskAssessmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(riskAssessmentId),
      visitId: visitId == null && nullToAbsent
          ? const Value.absent()
          : Value(visitId),
      healthDocumentId: healthDocumentId == null && nullToAbsent
          ? const Value.absent()
          : Value(healthDocumentId),
      pregnancyId: Value(pregnancyId),
      flagType: Value(flagType),
      flagKey: Value(flagKey),
      rulesVersion: Value(rulesVersion),
    );
  }

  factory LocalRiskFlag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRiskFlag(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      riskAssessmentId: serializer.fromJson<String?>(json['riskAssessmentId']),
      visitId: serializer.fromJson<String?>(json['visitId']),
      healthDocumentId: serializer.fromJson<String?>(json['healthDocumentId']),
      pregnancyId: serializer.fromJson<String>(json['pregnancyId']),
      flagType: serializer.fromJson<String>(json['flagType']),
      flagKey: serializer.fromJson<String>(json['flagKey']),
      rulesVersion: serializer.fromJson<String>(json['rulesVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'riskAssessmentId': serializer.toJson<String?>(riskAssessmentId),
      'visitId': serializer.toJson<String?>(visitId),
      'healthDocumentId': serializer.toJson<String?>(healthDocumentId),
      'pregnancyId': serializer.toJson<String>(pregnancyId),
      'flagType': serializer.toJson<String>(flagType),
      'flagKey': serializer.toJson<String>(flagKey),
      'rulesVersion': serializer.toJson<String>(rulesVersion),
    };
  }

  LocalRiskFlag copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    Value<String?> riskAssessmentId = const Value.absent(),
    Value<String?> visitId = const Value.absent(),
    Value<String?> healthDocumentId = const Value.absent(),
    String? pregnancyId,
    String? flagType,
    String? flagKey,
    String? rulesVersion,
  }) => LocalRiskFlag(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    riskAssessmentId: riskAssessmentId.present
        ? riskAssessmentId.value
        : this.riskAssessmentId,
    visitId: visitId.present ? visitId.value : this.visitId,
    healthDocumentId: healthDocumentId.present
        ? healthDocumentId.value
        : this.healthDocumentId,
    pregnancyId: pregnancyId ?? this.pregnancyId,
    flagType: flagType ?? this.flagType,
    flagKey: flagKey ?? this.flagKey,
    rulesVersion: rulesVersion ?? this.rulesVersion,
  );
  LocalRiskFlag copyWithCompanion(RiskFlagsCompanion data) {
    return LocalRiskFlag(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      riskAssessmentId: data.riskAssessmentId.present
          ? data.riskAssessmentId.value
          : this.riskAssessmentId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      healthDocumentId: data.healthDocumentId.present
          ? data.healthDocumentId.value
          : this.healthDocumentId,
      pregnancyId: data.pregnancyId.present
          ? data.pregnancyId.value
          : this.pregnancyId,
      flagType: data.flagType.present ? data.flagType.value : this.flagType,
      flagKey: data.flagKey.present ? data.flagKey.value : this.flagKey,
      rulesVersion: data.rulesVersion.present
          ? data.rulesVersion.value
          : this.rulesVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRiskFlag(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('riskAssessmentId: $riskAssessmentId, ')
          ..write('visitId: $visitId, ')
          ..write('healthDocumentId: $healthDocumentId, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('flagType: $flagType, ')
          ..write('flagKey: $flagKey, ')
          ..write('rulesVersion: $rulesVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    riskAssessmentId,
    visitId,
    healthDocumentId,
    pregnancyId,
    flagType,
    flagKey,
    rulesVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRiskFlag &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.riskAssessmentId == this.riskAssessmentId &&
          other.visitId == this.visitId &&
          other.healthDocumentId == this.healthDocumentId &&
          other.pregnancyId == this.pregnancyId &&
          other.flagType == this.flagType &&
          other.flagKey == this.flagKey &&
          other.rulesVersion == this.rulesVersion);
}

class RiskFlagsCompanion extends UpdateCompanion<LocalRiskFlag> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String?> riskAssessmentId;
  final Value<String?> visitId;
  final Value<String?> healthDocumentId;
  final Value<String> pregnancyId;
  final Value<String> flagType;
  final Value<String> flagKey;
  final Value<String> rulesVersion;
  final Value<int> rowid;
  const RiskFlagsCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.riskAssessmentId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.healthDocumentId = const Value.absent(),
    this.pregnancyId = const Value.absent(),
    this.flagType = const Value.absent(),
    this.flagKey = const Value.absent(),
    this.rulesVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RiskFlagsCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.riskAssessmentId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.healthDocumentId = const Value.absent(),
    required String pregnancyId,
    required String flagType,
    required String flagKey,
    required String rulesVersion,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       pregnancyId = Value(pregnancyId),
       flagType = Value(flagType),
       flagKey = Value(flagKey),
       rulesVersion = Value(rulesVersion);
  static Insertable<LocalRiskFlag> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? riskAssessmentId,
    Expression<String>? visitId,
    Expression<String>? healthDocumentId,
    Expression<String>? pregnancyId,
    Expression<String>? flagType,
    Expression<String>? flagKey,
    Expression<String>? rulesVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (riskAssessmentId != null) 'risk_assessment_id': riskAssessmentId,
      if (visitId != null) 'visit_id': visitId,
      if (healthDocumentId != null) 'health_document_id': healthDocumentId,
      if (pregnancyId != null) 'pregnancy_id': pregnancyId,
      if (flagType != null) 'flag_type': flagType,
      if (flagKey != null) 'flag_key': flagKey,
      if (rulesVersion != null) 'rules_version': rulesVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RiskFlagsCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String?>? riskAssessmentId,
    Value<String?>? visitId,
    Value<String?>? healthDocumentId,
    Value<String>? pregnancyId,
    Value<String>? flagType,
    Value<String>? flagKey,
    Value<String>? rulesVersion,
    Value<int>? rowid,
  }) {
    return RiskFlagsCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      riskAssessmentId: riskAssessmentId ?? this.riskAssessmentId,
      visitId: visitId ?? this.visitId,
      healthDocumentId: healthDocumentId ?? this.healthDocumentId,
      pregnancyId: pregnancyId ?? this.pregnancyId,
      flagType: flagType ?? this.flagType,
      flagKey: flagKey ?? this.flagKey,
      rulesVersion: rulesVersion ?? this.rulesVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (riskAssessmentId.present) {
      map['risk_assessment_id'] = Variable<String>(riskAssessmentId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (healthDocumentId.present) {
      map['health_document_id'] = Variable<String>(healthDocumentId.value);
    }
    if (pregnancyId.present) {
      map['pregnancy_id'] = Variable<String>(pregnancyId.value);
    }
    if (flagType.present) {
      map['flag_type'] = Variable<String>(flagType.value);
    }
    if (flagKey.present) {
      map['flag_key'] = Variable<String>(flagKey.value);
    }
    if (rulesVersion.present) {
      map['rules_version'] = Variable<String>(rulesVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RiskFlagsCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('riskAssessmentId: $riskAssessmentId, ')
          ..write('visitId: $visitId, ')
          ..write('healthDocumentId: $healthDocumentId, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('flagType: $flagType, ')
          ..write('flagKey: $flagKey, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReferralsTable extends Referrals
    with TableInfo<$ReferralsTable, LocalReferral> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReferralsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pregnancyIdMeta = const VerificationMeta(
    'pregnancyId',
  );
  @override
  late final GeneratedColumn<String> pregnancyId = GeneratedColumn<String>(
    'pregnancy_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _riskAssessmentIdMeta = const VerificationMeta(
    'riskAssessmentId',
  );
  @override
  late final GeneratedColumn<String> riskAssessmentId = GeneratedColumn<String>(
    'risk_assessment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hospitalIdMeta = const VerificationMeta(
    'hospitalId',
  );
  @override
  late final GeneratedColumn<String> hospitalId = GeneratedColumn<String>(
    'hospital_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _riskFactorsMeta = const VerificationMeta(
    'riskFactors',
  );
  @override
  late final GeneratedColumn<String> riskFactors = GeneratedColumn<String>(
    'risk_factors',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referredAtMeta = const VerificationMeta(
    'referredAt',
  );
  @override
  late final GeneratedColumn<DateTime> referredAt = GeneratedColumn<DateTime>(
    'referred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _followUpDueOnMeta = const VerificationMeta(
    'followUpDueOn',
  );
  @override
  late final GeneratedColumn<String> followUpDueOn = GeneratedColumn<String>(
    'follow_up_due_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attendedMeta = const VerificationMeta(
    'attended',
  );
  @override
  late final GeneratedColumn<bool> attended = GeneratedColumn<bool>(
    'attended',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("attended" IN (0, 1))',
    ),
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outcomeNoteMeta = const VerificationMeta(
    'outcomeNote',
  );
  @override
  late final GeneratedColumn<String> outcomeNote = GeneratedColumn<String>(
    'outcome_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outcomeRecordedAtMeta = const VerificationMeta(
    'outcomeRecordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> outcomeRecordedAt =
      GeneratedColumn<DateTime>(
        'outcome_recorded_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    pregnancyId,
    visitId,
    riskAssessmentId,
    hospitalId,
    riskFactors,
    referredAt,
    followUpDueOn,
    attended,
    outcome,
    outcomeNote,
    outcomeRecordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'referrals';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalReferral> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('pregnancy_id')) {
      context.handle(
        _pregnancyIdMeta,
        pregnancyId.isAcceptableOrUnknown(
          data['pregnancy_id']!,
          _pregnancyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pregnancyIdMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('risk_assessment_id')) {
      context.handle(
        _riskAssessmentIdMeta,
        riskAssessmentId.isAcceptableOrUnknown(
          data['risk_assessment_id']!,
          _riskAssessmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_riskAssessmentIdMeta);
    }
    if (data.containsKey('hospital_id')) {
      context.handle(
        _hospitalIdMeta,
        hospitalId.isAcceptableOrUnknown(data['hospital_id']!, _hospitalIdMeta),
      );
    }
    if (data.containsKey('risk_factors')) {
      context.handle(
        _riskFactorsMeta,
        riskFactors.isAcceptableOrUnknown(
          data['risk_factors']!,
          _riskFactorsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_riskFactorsMeta);
    }
    if (data.containsKey('referred_at')) {
      context.handle(
        _referredAtMeta,
        referredAt.isAcceptableOrUnknown(data['referred_at']!, _referredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_referredAtMeta);
    }
    if (data.containsKey('follow_up_due_on')) {
      context.handle(
        _followUpDueOnMeta,
        followUpDueOn.isAcceptableOrUnknown(
          data['follow_up_due_on']!,
          _followUpDueOnMeta,
        ),
      );
    }
    if (data.containsKey('attended')) {
      context.handle(
        _attendedMeta,
        attended.isAcceptableOrUnknown(data['attended']!, _attendedMeta),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('outcome_note')) {
      context.handle(
        _outcomeNoteMeta,
        outcomeNote.isAcceptableOrUnknown(
          data['outcome_note']!,
          _outcomeNoteMeta,
        ),
      );
    }
    if (data.containsKey('outcome_recorded_at')) {
      context.handle(
        _outcomeRecordedAtMeta,
        outcomeRecordedAt.isAcceptableOrUnknown(
          data['outcome_recorded_at']!,
          _outcomeRecordedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReferral map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReferral(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      pregnancyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pregnancy_id'],
      )!,
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      riskAssessmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}risk_assessment_id'],
      )!,
      hospitalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hospital_id'],
      ),
      riskFactors: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}risk_factors'],
      )!,
      referredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}referred_at'],
      )!,
      followUpDueOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}follow_up_due_on'],
      ),
      attended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}attended'],
      ),
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      outcomeNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome_note'],
      ),
      outcomeRecordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}outcome_recorded_at'],
      ),
    );
  }

  @override
  $ReferralsTable createAlias(String alias) {
    return $ReferralsTable(attachedDatabase, alias);
  }
}

class LocalReferral extends DataClass implements Insertable<LocalReferral> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;
  final String pregnancyId;
  final String visitId;
  final String riskAssessmentId;

  /// Null when no facility is registered for the area.
  final String? hospitalId;

  /// JSON: the IDs of the rules, model phrase and flags behind the result.
  final String riskFactors;
  final DateTime referredAt;

  /// YYYY-MM-DD: when the LHW wants to check on her again.
  final String? followUpDueOn;

  /// Null until the outcome is recorded.
  final bool? attended;

  /// treated_sent_home, admitted, referred_onward or other.
  final String? outcome;
  final String? outcomeNote;
  final DateTime? outcomeRecordedAt;
  const LocalReferral({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    required this.pregnancyId,
    required this.visitId,
    required this.riskAssessmentId,
    this.hospitalId,
    required this.riskFactors,
    required this.referredAt,
    this.followUpDueOn,
    this.attended,
    this.outcome,
    this.outcomeNote,
    this.outcomeRecordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    map['pregnancy_id'] = Variable<String>(pregnancyId);
    map['visit_id'] = Variable<String>(visitId);
    map['risk_assessment_id'] = Variable<String>(riskAssessmentId);
    if (!nullToAbsent || hospitalId != null) {
      map['hospital_id'] = Variable<String>(hospitalId);
    }
    map['risk_factors'] = Variable<String>(riskFactors);
    map['referred_at'] = Variable<DateTime>(referredAt);
    if (!nullToAbsent || followUpDueOn != null) {
      map['follow_up_due_on'] = Variable<String>(followUpDueOn);
    }
    if (!nullToAbsent || attended != null) {
      map['attended'] = Variable<bool>(attended);
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    if (!nullToAbsent || outcomeNote != null) {
      map['outcome_note'] = Variable<String>(outcomeNote);
    }
    if (!nullToAbsent || outcomeRecordedAt != null) {
      map['outcome_recorded_at'] = Variable<DateTime>(outcomeRecordedAt);
    }
    return map;
  }

  ReferralsCompanion toCompanion(bool nullToAbsent) {
    return ReferralsCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      pregnancyId: Value(pregnancyId),
      visitId: Value(visitId),
      riskAssessmentId: Value(riskAssessmentId),
      hospitalId: hospitalId == null && nullToAbsent
          ? const Value.absent()
          : Value(hospitalId),
      riskFactors: Value(riskFactors),
      referredAt: Value(referredAt),
      followUpDueOn: followUpDueOn == null && nullToAbsent
          ? const Value.absent()
          : Value(followUpDueOn),
      attended: attended == null && nullToAbsent
          ? const Value.absent()
          : Value(attended),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      outcomeNote: outcomeNote == null && nullToAbsent
          ? const Value.absent()
          : Value(outcomeNote),
      outcomeRecordedAt: outcomeRecordedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(outcomeRecordedAt),
    );
  }

  factory LocalReferral.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReferral(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      pregnancyId: serializer.fromJson<String>(json['pregnancyId']),
      visitId: serializer.fromJson<String>(json['visitId']),
      riskAssessmentId: serializer.fromJson<String>(json['riskAssessmentId']),
      hospitalId: serializer.fromJson<String?>(json['hospitalId']),
      riskFactors: serializer.fromJson<String>(json['riskFactors']),
      referredAt: serializer.fromJson<DateTime>(json['referredAt']),
      followUpDueOn: serializer.fromJson<String?>(json['followUpDueOn']),
      attended: serializer.fromJson<bool?>(json['attended']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      outcomeNote: serializer.fromJson<String?>(json['outcomeNote']),
      outcomeRecordedAt: serializer.fromJson<DateTime?>(
        json['outcomeRecordedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'pregnancyId': serializer.toJson<String>(pregnancyId),
      'visitId': serializer.toJson<String>(visitId),
      'riskAssessmentId': serializer.toJson<String>(riskAssessmentId),
      'hospitalId': serializer.toJson<String?>(hospitalId),
      'riskFactors': serializer.toJson<String>(riskFactors),
      'referredAt': serializer.toJson<DateTime>(referredAt),
      'followUpDueOn': serializer.toJson<String?>(followUpDueOn),
      'attended': serializer.toJson<bool?>(attended),
      'outcome': serializer.toJson<String?>(outcome),
      'outcomeNote': serializer.toJson<String?>(outcomeNote),
      'outcomeRecordedAt': serializer.toJson<DateTime?>(outcomeRecordedAt),
    };
  }

  LocalReferral copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    String? pregnancyId,
    String? visitId,
    String? riskAssessmentId,
    Value<String?> hospitalId = const Value.absent(),
    String? riskFactors,
    DateTime? referredAt,
    Value<String?> followUpDueOn = const Value.absent(),
    Value<bool?> attended = const Value.absent(),
    Value<String?> outcome = const Value.absent(),
    Value<String?> outcomeNote = const Value.absent(),
    Value<DateTime?> outcomeRecordedAt = const Value.absent(),
  }) => LocalReferral(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    pregnancyId: pregnancyId ?? this.pregnancyId,
    visitId: visitId ?? this.visitId,
    riskAssessmentId: riskAssessmentId ?? this.riskAssessmentId,
    hospitalId: hospitalId.present ? hospitalId.value : this.hospitalId,
    riskFactors: riskFactors ?? this.riskFactors,
    referredAt: referredAt ?? this.referredAt,
    followUpDueOn: followUpDueOn.present
        ? followUpDueOn.value
        : this.followUpDueOn,
    attended: attended.present ? attended.value : this.attended,
    outcome: outcome.present ? outcome.value : this.outcome,
    outcomeNote: outcomeNote.present ? outcomeNote.value : this.outcomeNote,
    outcomeRecordedAt: outcomeRecordedAt.present
        ? outcomeRecordedAt.value
        : this.outcomeRecordedAt,
  );
  LocalReferral copyWithCompanion(ReferralsCompanion data) {
    return LocalReferral(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      pregnancyId: data.pregnancyId.present
          ? data.pregnancyId.value
          : this.pregnancyId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      riskAssessmentId: data.riskAssessmentId.present
          ? data.riskAssessmentId.value
          : this.riskAssessmentId,
      hospitalId: data.hospitalId.present
          ? data.hospitalId.value
          : this.hospitalId,
      riskFactors: data.riskFactors.present
          ? data.riskFactors.value
          : this.riskFactors,
      referredAt: data.referredAt.present
          ? data.referredAt.value
          : this.referredAt,
      followUpDueOn: data.followUpDueOn.present
          ? data.followUpDueOn.value
          : this.followUpDueOn,
      attended: data.attended.present ? data.attended.value : this.attended,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      outcomeNote: data.outcomeNote.present
          ? data.outcomeNote.value
          : this.outcomeNote,
      outcomeRecordedAt: data.outcomeRecordedAt.present
          ? data.outcomeRecordedAt.value
          : this.outcomeRecordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReferral(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('visitId: $visitId, ')
          ..write('riskAssessmentId: $riskAssessmentId, ')
          ..write('hospitalId: $hospitalId, ')
          ..write('riskFactors: $riskFactors, ')
          ..write('referredAt: $referredAt, ')
          ..write('followUpDueOn: $followUpDueOn, ')
          ..write('attended: $attended, ')
          ..write('outcome: $outcome, ')
          ..write('outcomeNote: $outcomeNote, ')
          ..write('outcomeRecordedAt: $outcomeRecordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    pregnancyId,
    visitId,
    riskAssessmentId,
    hospitalId,
    riskFactors,
    referredAt,
    followUpDueOn,
    attended,
    outcome,
    outcomeNote,
    outcomeRecordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReferral &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.pregnancyId == this.pregnancyId &&
          other.visitId == this.visitId &&
          other.riskAssessmentId == this.riskAssessmentId &&
          other.hospitalId == this.hospitalId &&
          other.riskFactors == this.riskFactors &&
          other.referredAt == this.referredAt &&
          other.followUpDueOn == this.followUpDueOn &&
          other.attended == this.attended &&
          other.outcome == this.outcome &&
          other.outcomeNote == this.outcomeNote &&
          other.outcomeRecordedAt == this.outcomeRecordedAt);
}

class ReferralsCompanion extends UpdateCompanion<LocalReferral> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String> pregnancyId;
  final Value<String> visitId;
  final Value<String> riskAssessmentId;
  final Value<String?> hospitalId;
  final Value<String> riskFactors;
  final Value<DateTime> referredAt;
  final Value<String?> followUpDueOn;
  final Value<bool?> attended;
  final Value<String?> outcome;
  final Value<String?> outcomeNote;
  final Value<DateTime?> outcomeRecordedAt;
  final Value<int> rowid;
  const ReferralsCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.pregnancyId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.riskAssessmentId = const Value.absent(),
    this.hospitalId = const Value.absent(),
    this.riskFactors = const Value.absent(),
    this.referredAt = const Value.absent(),
    this.followUpDueOn = const Value.absent(),
    this.attended = const Value.absent(),
    this.outcome = const Value.absent(),
    this.outcomeNote = const Value.absent(),
    this.outcomeRecordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReferralsCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    required String pregnancyId,
    required String visitId,
    required String riskAssessmentId,
    this.hospitalId = const Value.absent(),
    required String riskFactors,
    required DateTime referredAt,
    this.followUpDueOn = const Value.absent(),
    this.attended = const Value.absent(),
    this.outcome = const Value.absent(),
    this.outcomeNote = const Value.absent(),
    this.outcomeRecordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       pregnancyId = Value(pregnancyId),
       visitId = Value(visitId),
       riskAssessmentId = Value(riskAssessmentId),
       riskFactors = Value(riskFactors),
       referredAt = Value(referredAt);
  static Insertable<LocalReferral> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? pregnancyId,
    Expression<String>? visitId,
    Expression<String>? riskAssessmentId,
    Expression<String>? hospitalId,
    Expression<String>? riskFactors,
    Expression<DateTime>? referredAt,
    Expression<String>? followUpDueOn,
    Expression<bool>? attended,
    Expression<String>? outcome,
    Expression<String>? outcomeNote,
    Expression<DateTime>? outcomeRecordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (pregnancyId != null) 'pregnancy_id': pregnancyId,
      if (visitId != null) 'visit_id': visitId,
      if (riskAssessmentId != null) 'risk_assessment_id': riskAssessmentId,
      if (hospitalId != null) 'hospital_id': hospitalId,
      if (riskFactors != null) 'risk_factors': riskFactors,
      if (referredAt != null) 'referred_at': referredAt,
      if (followUpDueOn != null) 'follow_up_due_on': followUpDueOn,
      if (attended != null) 'attended': attended,
      if (outcome != null) 'outcome': outcome,
      if (outcomeNote != null) 'outcome_note': outcomeNote,
      if (outcomeRecordedAt != null) 'outcome_recorded_at': outcomeRecordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReferralsCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String>? pregnancyId,
    Value<String>? visitId,
    Value<String>? riskAssessmentId,
    Value<String?>? hospitalId,
    Value<String>? riskFactors,
    Value<DateTime>? referredAt,
    Value<String?>? followUpDueOn,
    Value<bool?>? attended,
    Value<String?>? outcome,
    Value<String?>? outcomeNote,
    Value<DateTime?>? outcomeRecordedAt,
    Value<int>? rowid,
  }) {
    return ReferralsCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      pregnancyId: pregnancyId ?? this.pregnancyId,
      visitId: visitId ?? this.visitId,
      riskAssessmentId: riskAssessmentId ?? this.riskAssessmentId,
      hospitalId: hospitalId ?? this.hospitalId,
      riskFactors: riskFactors ?? this.riskFactors,
      referredAt: referredAt ?? this.referredAt,
      followUpDueOn: followUpDueOn ?? this.followUpDueOn,
      attended: attended ?? this.attended,
      outcome: outcome ?? this.outcome,
      outcomeNote: outcomeNote ?? this.outcomeNote,
      outcomeRecordedAt: outcomeRecordedAt ?? this.outcomeRecordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (pregnancyId.present) {
      map['pregnancy_id'] = Variable<String>(pregnancyId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (riskAssessmentId.present) {
      map['risk_assessment_id'] = Variable<String>(riskAssessmentId.value);
    }
    if (hospitalId.present) {
      map['hospital_id'] = Variable<String>(hospitalId.value);
    }
    if (riskFactors.present) {
      map['risk_factors'] = Variable<String>(riskFactors.value);
    }
    if (referredAt.present) {
      map['referred_at'] = Variable<DateTime>(referredAt.value);
    }
    if (followUpDueOn.present) {
      map['follow_up_due_on'] = Variable<String>(followUpDueOn.value);
    }
    if (attended.present) {
      map['attended'] = Variable<bool>(attended.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (outcomeNote.present) {
      map['outcome_note'] = Variable<String>(outcomeNote.value);
    }
    if (outcomeRecordedAt.present) {
      map['outcome_recorded_at'] = Variable<DateTime>(outcomeRecordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReferralsCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('visitId: $visitId, ')
          ..write('riskAssessmentId: $riskAssessmentId, ')
          ..write('hospitalId: $hospitalId, ')
          ..write('riskFactors: $riskFactors, ')
          ..write('referredAt: $referredAt, ')
          ..write('followUpDueOn: $followUpDueOn, ')
          ..write('attended: $attended, ')
          ..write('outcome: $outcome, ')
          ..write('outcomeNote: $outcomeNote, ')
          ..write('outcomeRecordedAt: $outcomeRecordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmergencyAlertsTable extends EmergencyAlerts
    with TableInfo<$EmergencyAlertsTable, LocalEmergencyAlert> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmergencyAlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pregnancyIdMeta = const VerificationMeta(
    'pregnancyId',
  );
  @override
  late final GeneratedColumn<String> pregnancyId = GeneratedColumn<String>(
    'pregnancy_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _riskAssessmentIdMeta = const VerificationMeta(
    'riskAssessmentId',
  );
  @override
  late final GeneratedColumn<String> riskAssessmentId = GeneratedColumn<String>(
    'risk_assessment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visitRecordedAtMeta = const VerificationMeta(
    'visitRecordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> visitRecordedAt =
      GeneratedColumn<DateTime>(
        'visit_recorded_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _raisedAtMeta = const VerificationMeta(
    'raisedAt',
  );
  @override
  late final GeneratedColumn<DateTime> raisedAt = GeneratedColumn<DateTime>(
    'raised_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _escalationSecondsMeta = const VerificationMeta(
    'escalationSeconds',
  );
  @override
  late final GeneratedColumn<int> escalationSeconds = GeneratedColumn<int>(
    'escalation_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _escalationPromptedAtMeta =
      const VerificationMeta('escalationPromptedAt');
  @override
  late final GeneratedColumn<DateTime> escalationPromptedAt =
      GeneratedColumn<DateTime>(
        'escalation_prompted_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closeReasonMeta = const VerificationMeta(
    'closeReason',
  );
  @override
  late final GeneratedColumn<String> closeReason = GeneratedColumn<String>(
    'close_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusCheckedAtMeta = const VerificationMeta(
    'statusCheckedAt',
  );
  @override
  late final GeneratedColumn<DateTime> statusCheckedAt =
      GeneratedColumn<DateTime>(
        'status_checked_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _valuesConfirmedMeta = const VerificationMeta(
    'valuesConfirmed',
  );
  @override
  late final GeneratedColumn<bool> valuesConfirmed = GeneratedColumn<bool>(
    'values_confirmed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("values_confirmed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    pregnancyId,
    visitId,
    riskAssessmentId,
    visitRecordedAt,
    raisedAt,
    escalationSeconds,
    escalationPromptedAt,
    closedAt,
    closeReason,
    receivedAt,
    statusCheckedAt,
    valuesConfirmed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emergency_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalEmergencyAlert> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('pregnancy_id')) {
      context.handle(
        _pregnancyIdMeta,
        pregnancyId.isAcceptableOrUnknown(
          data['pregnancy_id']!,
          _pregnancyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pregnancyIdMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('risk_assessment_id')) {
      context.handle(
        _riskAssessmentIdMeta,
        riskAssessmentId.isAcceptableOrUnknown(
          data['risk_assessment_id']!,
          _riskAssessmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_riskAssessmentIdMeta);
    }
    if (data.containsKey('visit_recorded_at')) {
      context.handle(
        _visitRecordedAtMeta,
        visitRecordedAt.isAcceptableOrUnknown(
          data['visit_recorded_at']!,
          _visitRecordedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_visitRecordedAtMeta);
    }
    if (data.containsKey('raised_at')) {
      context.handle(
        _raisedAtMeta,
        raisedAt.isAcceptableOrUnknown(data['raised_at']!, _raisedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_raisedAtMeta);
    }
    if (data.containsKey('escalation_seconds')) {
      context.handle(
        _escalationSecondsMeta,
        escalationSeconds.isAcceptableOrUnknown(
          data['escalation_seconds']!,
          _escalationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('escalation_prompted_at')) {
      context.handle(
        _escalationPromptedAtMeta,
        escalationPromptedAt.isAcceptableOrUnknown(
          data['escalation_prompted_at']!,
          _escalationPromptedAtMeta,
        ),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('close_reason')) {
      context.handle(
        _closeReasonMeta,
        closeReason.isAcceptableOrUnknown(
          data['close_reason']!,
          _closeReasonMeta,
        ),
      );
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    }
    if (data.containsKey('status_checked_at')) {
      context.handle(
        _statusCheckedAtMeta,
        statusCheckedAt.isAcceptableOrUnknown(
          data['status_checked_at']!,
          _statusCheckedAtMeta,
        ),
      );
    }
    if (data.containsKey('values_confirmed')) {
      context.handle(
        _valuesConfirmedMeta,
        valuesConfirmed.isAcceptableOrUnknown(
          data['values_confirmed']!,
          _valuesConfirmedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalEmergencyAlert map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalEmergencyAlert(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      pregnancyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pregnancy_id'],
      )!,
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      riskAssessmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}risk_assessment_id'],
      )!,
      visitRecordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}visit_recorded_at'],
      )!,
      raisedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}raised_at'],
      )!,
      escalationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}escalation_seconds'],
      ),
      escalationPromptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}escalation_prompted_at'],
      ),
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      closeReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}close_reason'],
      ),
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      ),
      statusCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}status_checked_at'],
      ),
      valuesConfirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}values_confirmed'],
      )!,
    );
  }

  @override
  $EmergencyAlertsTable createAlias(String alias) {
    return $EmergencyAlertsTable(attachedDatabase, alias);
  }
}

class LocalEmergencyAlert extends DataClass
    implements Insertable<LocalEmergencyAlert> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;
  final String pregnancyId;
  final String visitId;
  final String riskAssessmentId;
  final DateTime visitRecordedAt;

  /// The escalation timer runs from here.
  final DateTime raisedAt;

  /// Seconds from [raisedAt] to the first attempt.
  final int? escalationSeconds;
  final DateTime? escalationPromptedAt;
  final DateTime? closedAt;

  /// referral_done, supervisor_reached, false_alarm or value_corrected.
  final String? closeReason;

  /// Only on this phone: the server's receipt for the Internet option, when the
  /// status was last checked, and whether the LHW said the typed values are right.
  final DateTime? receivedAt;
  final DateTime? statusCheckedAt;
  final bool valuesConfirmed;
  const LocalEmergencyAlert({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    required this.pregnancyId,
    required this.visitId,
    required this.riskAssessmentId,
    required this.visitRecordedAt,
    required this.raisedAt,
    this.escalationSeconds,
    this.escalationPromptedAt,
    this.closedAt,
    this.closeReason,
    this.receivedAt,
    this.statusCheckedAt,
    required this.valuesConfirmed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    map['pregnancy_id'] = Variable<String>(pregnancyId);
    map['visit_id'] = Variable<String>(visitId);
    map['risk_assessment_id'] = Variable<String>(riskAssessmentId);
    map['visit_recorded_at'] = Variable<DateTime>(visitRecordedAt);
    map['raised_at'] = Variable<DateTime>(raisedAt);
    if (!nullToAbsent || escalationSeconds != null) {
      map['escalation_seconds'] = Variable<int>(escalationSeconds);
    }
    if (!nullToAbsent || escalationPromptedAt != null) {
      map['escalation_prompted_at'] = Variable<DateTime>(escalationPromptedAt);
    }
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    if (!nullToAbsent || closeReason != null) {
      map['close_reason'] = Variable<String>(closeReason);
    }
    if (!nullToAbsent || receivedAt != null) {
      map['received_at'] = Variable<DateTime>(receivedAt);
    }
    if (!nullToAbsent || statusCheckedAt != null) {
      map['status_checked_at'] = Variable<DateTime>(statusCheckedAt);
    }
    map['values_confirmed'] = Variable<bool>(valuesConfirmed);
    return map;
  }

  EmergencyAlertsCompanion toCompanion(bool nullToAbsent) {
    return EmergencyAlertsCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      pregnancyId: Value(pregnancyId),
      visitId: Value(visitId),
      riskAssessmentId: Value(riskAssessmentId),
      visitRecordedAt: Value(visitRecordedAt),
      raisedAt: Value(raisedAt),
      escalationSeconds: escalationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(escalationSeconds),
      escalationPromptedAt: escalationPromptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(escalationPromptedAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      closeReason: closeReason == null && nullToAbsent
          ? const Value.absent()
          : Value(closeReason),
      receivedAt: receivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedAt),
      statusCheckedAt: statusCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(statusCheckedAt),
      valuesConfirmed: Value(valuesConfirmed),
    );
  }

  factory LocalEmergencyAlert.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalEmergencyAlert(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      pregnancyId: serializer.fromJson<String>(json['pregnancyId']),
      visitId: serializer.fromJson<String>(json['visitId']),
      riskAssessmentId: serializer.fromJson<String>(json['riskAssessmentId']),
      visitRecordedAt: serializer.fromJson<DateTime>(json['visitRecordedAt']),
      raisedAt: serializer.fromJson<DateTime>(json['raisedAt']),
      escalationSeconds: serializer.fromJson<int?>(json['escalationSeconds']),
      escalationPromptedAt: serializer.fromJson<DateTime?>(
        json['escalationPromptedAt'],
      ),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      closeReason: serializer.fromJson<String?>(json['closeReason']),
      receivedAt: serializer.fromJson<DateTime?>(json['receivedAt']),
      statusCheckedAt: serializer.fromJson<DateTime?>(json['statusCheckedAt']),
      valuesConfirmed: serializer.fromJson<bool>(json['valuesConfirmed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'pregnancyId': serializer.toJson<String>(pregnancyId),
      'visitId': serializer.toJson<String>(visitId),
      'riskAssessmentId': serializer.toJson<String>(riskAssessmentId),
      'visitRecordedAt': serializer.toJson<DateTime>(visitRecordedAt),
      'raisedAt': serializer.toJson<DateTime>(raisedAt),
      'escalationSeconds': serializer.toJson<int?>(escalationSeconds),
      'escalationPromptedAt': serializer.toJson<DateTime?>(
        escalationPromptedAt,
      ),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'closeReason': serializer.toJson<String?>(closeReason),
      'receivedAt': serializer.toJson<DateTime?>(receivedAt),
      'statusCheckedAt': serializer.toJson<DateTime?>(statusCheckedAt),
      'valuesConfirmed': serializer.toJson<bool>(valuesConfirmed),
    };
  }

  LocalEmergencyAlert copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    String? pregnancyId,
    String? visitId,
    String? riskAssessmentId,
    DateTime? visitRecordedAt,
    DateTime? raisedAt,
    Value<int?> escalationSeconds = const Value.absent(),
    Value<DateTime?> escalationPromptedAt = const Value.absent(),
    Value<DateTime?> closedAt = const Value.absent(),
    Value<String?> closeReason = const Value.absent(),
    Value<DateTime?> receivedAt = const Value.absent(),
    Value<DateTime?> statusCheckedAt = const Value.absent(),
    bool? valuesConfirmed,
  }) => LocalEmergencyAlert(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    pregnancyId: pregnancyId ?? this.pregnancyId,
    visitId: visitId ?? this.visitId,
    riskAssessmentId: riskAssessmentId ?? this.riskAssessmentId,
    visitRecordedAt: visitRecordedAt ?? this.visitRecordedAt,
    raisedAt: raisedAt ?? this.raisedAt,
    escalationSeconds: escalationSeconds.present
        ? escalationSeconds.value
        : this.escalationSeconds,
    escalationPromptedAt: escalationPromptedAt.present
        ? escalationPromptedAt.value
        : this.escalationPromptedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    closeReason: closeReason.present ? closeReason.value : this.closeReason,
    receivedAt: receivedAt.present ? receivedAt.value : this.receivedAt,
    statusCheckedAt: statusCheckedAt.present
        ? statusCheckedAt.value
        : this.statusCheckedAt,
    valuesConfirmed: valuesConfirmed ?? this.valuesConfirmed,
  );
  LocalEmergencyAlert copyWithCompanion(EmergencyAlertsCompanion data) {
    return LocalEmergencyAlert(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      pregnancyId: data.pregnancyId.present
          ? data.pregnancyId.value
          : this.pregnancyId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      riskAssessmentId: data.riskAssessmentId.present
          ? data.riskAssessmentId.value
          : this.riskAssessmentId,
      visitRecordedAt: data.visitRecordedAt.present
          ? data.visitRecordedAt.value
          : this.visitRecordedAt,
      raisedAt: data.raisedAt.present ? data.raisedAt.value : this.raisedAt,
      escalationSeconds: data.escalationSeconds.present
          ? data.escalationSeconds.value
          : this.escalationSeconds,
      escalationPromptedAt: data.escalationPromptedAt.present
          ? data.escalationPromptedAt.value
          : this.escalationPromptedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      closeReason: data.closeReason.present
          ? data.closeReason.value
          : this.closeReason,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      statusCheckedAt: data.statusCheckedAt.present
          ? data.statusCheckedAt.value
          : this.statusCheckedAt,
      valuesConfirmed: data.valuesConfirmed.present
          ? data.valuesConfirmed.value
          : this.valuesConfirmed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalEmergencyAlert(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('visitId: $visitId, ')
          ..write('riskAssessmentId: $riskAssessmentId, ')
          ..write('visitRecordedAt: $visitRecordedAt, ')
          ..write('raisedAt: $raisedAt, ')
          ..write('escalationSeconds: $escalationSeconds, ')
          ..write('escalationPromptedAt: $escalationPromptedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('closeReason: $closeReason, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('statusCheckedAt: $statusCheckedAt, ')
          ..write('valuesConfirmed: $valuesConfirmed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    pregnancyId,
    visitId,
    riskAssessmentId,
    visitRecordedAt,
    raisedAt,
    escalationSeconds,
    escalationPromptedAt,
    closedAt,
    closeReason,
    receivedAt,
    statusCheckedAt,
    valuesConfirmed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalEmergencyAlert &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.pregnancyId == this.pregnancyId &&
          other.visitId == this.visitId &&
          other.riskAssessmentId == this.riskAssessmentId &&
          other.visitRecordedAt == this.visitRecordedAt &&
          other.raisedAt == this.raisedAt &&
          other.escalationSeconds == this.escalationSeconds &&
          other.escalationPromptedAt == this.escalationPromptedAt &&
          other.closedAt == this.closedAt &&
          other.closeReason == this.closeReason &&
          other.receivedAt == this.receivedAt &&
          other.statusCheckedAt == this.statusCheckedAt &&
          other.valuesConfirmed == this.valuesConfirmed);
}

class EmergencyAlertsCompanion extends UpdateCompanion<LocalEmergencyAlert> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String> pregnancyId;
  final Value<String> visitId;
  final Value<String> riskAssessmentId;
  final Value<DateTime> visitRecordedAt;
  final Value<DateTime> raisedAt;
  final Value<int?> escalationSeconds;
  final Value<DateTime?> escalationPromptedAt;
  final Value<DateTime?> closedAt;
  final Value<String?> closeReason;
  final Value<DateTime?> receivedAt;
  final Value<DateTime?> statusCheckedAt;
  final Value<bool> valuesConfirmed;
  final Value<int> rowid;
  const EmergencyAlertsCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.pregnancyId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.riskAssessmentId = const Value.absent(),
    this.visitRecordedAt = const Value.absent(),
    this.raisedAt = const Value.absent(),
    this.escalationSeconds = const Value.absent(),
    this.escalationPromptedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.closeReason = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.statusCheckedAt = const Value.absent(),
    this.valuesConfirmed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmergencyAlertsCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    required String pregnancyId,
    required String visitId,
    required String riskAssessmentId,
    required DateTime visitRecordedAt,
    required DateTime raisedAt,
    this.escalationSeconds = const Value.absent(),
    this.escalationPromptedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.closeReason = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.statusCheckedAt = const Value.absent(),
    this.valuesConfirmed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       pregnancyId = Value(pregnancyId),
       visitId = Value(visitId),
       riskAssessmentId = Value(riskAssessmentId),
       visitRecordedAt = Value(visitRecordedAt),
       raisedAt = Value(raisedAt);
  static Insertable<LocalEmergencyAlert> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? pregnancyId,
    Expression<String>? visitId,
    Expression<String>? riskAssessmentId,
    Expression<DateTime>? visitRecordedAt,
    Expression<DateTime>? raisedAt,
    Expression<int>? escalationSeconds,
    Expression<DateTime>? escalationPromptedAt,
    Expression<DateTime>? closedAt,
    Expression<String>? closeReason,
    Expression<DateTime>? receivedAt,
    Expression<DateTime>? statusCheckedAt,
    Expression<bool>? valuesConfirmed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (pregnancyId != null) 'pregnancy_id': pregnancyId,
      if (visitId != null) 'visit_id': visitId,
      if (riskAssessmentId != null) 'risk_assessment_id': riskAssessmentId,
      if (visitRecordedAt != null) 'visit_recorded_at': visitRecordedAt,
      if (raisedAt != null) 'raised_at': raisedAt,
      if (escalationSeconds != null) 'escalation_seconds': escalationSeconds,
      if (escalationPromptedAt != null)
        'escalation_prompted_at': escalationPromptedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (closeReason != null) 'close_reason': closeReason,
      if (receivedAt != null) 'received_at': receivedAt,
      if (statusCheckedAt != null) 'status_checked_at': statusCheckedAt,
      if (valuesConfirmed != null) 'values_confirmed': valuesConfirmed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmergencyAlertsCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String>? pregnancyId,
    Value<String>? visitId,
    Value<String>? riskAssessmentId,
    Value<DateTime>? visitRecordedAt,
    Value<DateTime>? raisedAt,
    Value<int?>? escalationSeconds,
    Value<DateTime?>? escalationPromptedAt,
    Value<DateTime?>? closedAt,
    Value<String?>? closeReason,
    Value<DateTime?>? receivedAt,
    Value<DateTime?>? statusCheckedAt,
    Value<bool>? valuesConfirmed,
    Value<int>? rowid,
  }) {
    return EmergencyAlertsCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      pregnancyId: pregnancyId ?? this.pregnancyId,
      visitId: visitId ?? this.visitId,
      riskAssessmentId: riskAssessmentId ?? this.riskAssessmentId,
      visitRecordedAt: visitRecordedAt ?? this.visitRecordedAt,
      raisedAt: raisedAt ?? this.raisedAt,
      escalationSeconds: escalationSeconds ?? this.escalationSeconds,
      escalationPromptedAt: escalationPromptedAt ?? this.escalationPromptedAt,
      closedAt: closedAt ?? this.closedAt,
      closeReason: closeReason ?? this.closeReason,
      receivedAt: receivedAt ?? this.receivedAt,
      statusCheckedAt: statusCheckedAt ?? this.statusCheckedAt,
      valuesConfirmed: valuesConfirmed ?? this.valuesConfirmed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (pregnancyId.present) {
      map['pregnancy_id'] = Variable<String>(pregnancyId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (riskAssessmentId.present) {
      map['risk_assessment_id'] = Variable<String>(riskAssessmentId.value);
    }
    if (visitRecordedAt.present) {
      map['visit_recorded_at'] = Variable<DateTime>(visitRecordedAt.value);
    }
    if (raisedAt.present) {
      map['raised_at'] = Variable<DateTime>(raisedAt.value);
    }
    if (escalationSeconds.present) {
      map['escalation_seconds'] = Variable<int>(escalationSeconds.value);
    }
    if (escalationPromptedAt.present) {
      map['escalation_prompted_at'] = Variable<DateTime>(
        escalationPromptedAt.value,
      );
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (closeReason.present) {
      map['close_reason'] = Variable<String>(closeReason.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (statusCheckedAt.present) {
      map['status_checked_at'] = Variable<DateTime>(statusCheckedAt.value);
    }
    if (valuesConfirmed.present) {
      map['values_confirmed'] = Variable<bool>(valuesConfirmed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyAlertsCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('pregnancyId: $pregnancyId, ')
          ..write('visitId: $visitId, ')
          ..write('riskAssessmentId: $riskAssessmentId, ')
          ..write('visitRecordedAt: $visitRecordedAt, ')
          ..write('raisedAt: $raisedAt, ')
          ..write('escalationSeconds: $escalationSeconds, ')
          ..write('escalationPromptedAt: $escalationPromptedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('closeReason: $closeReason, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('statusCheckedAt: $statusCheckedAt, ')
          ..write('valuesConfirmed: $valuesConfirmed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlertAttemptsTable extends AlertAttempts
    with TableInfo<$AlertAttemptsTable, LocalAlertAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertIdMeta = const VerificationMeta(
    'alertId',
  );
  @override
  late final GeneratedColumn<String> alertId = GeneratedColumn<String>(
    'alert_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipientMeta = const VerificationMeta(
    'recipient',
  );
  @override
  late final GeneratedColumn<String> recipient = GeneratedColumn<String>(
    'recipient',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confirmationMeta = const VerificationMeta(
    'confirmation',
  );
  @override
  late final GeneratedColumn<String> confirmation = GeneratedColumn<String>(
    'confirmation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptedAtMeta = const VerificationMeta(
    'attemptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> attemptedAt = GeneratedColumn<DateTime>(
    'attempted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    alertId,
    channel,
    recipient,
    status,
    confirmation,
    attemptedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalAlertAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('alert_id')) {
      context.handle(
        _alertIdMeta,
        alertId.isAcceptableOrUnknown(data['alert_id']!, _alertIdMeta),
      );
    } else if (isInserting) {
      context.missing(_alertIdMeta);
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('recipient')) {
      context.handle(
        _recipientMeta,
        recipient.isAcceptableOrUnknown(data['recipient']!, _recipientMeta),
      );
    } else if (isInserting) {
      context.missing(_recipientMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('confirmation')) {
      context.handle(
        _confirmationMeta,
        confirmation.isAcceptableOrUnknown(
          data['confirmation']!,
          _confirmationMeta,
        ),
      );
    }
    if (data.containsKey('attempted_at')) {
      context.handle(
        _attemptedAtMeta,
        attemptedAt.isAcceptableOrUnknown(
          data['attempted_at']!,
          _attemptedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attemptedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalAlertAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAlertAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      alertId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_id'],
      )!,
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      recipient: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      confirmation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confirmation'],
      ),
      attemptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}attempted_at'],
      )!,
    );
  }

  @override
  $AlertAttemptsTable createAlias(String alias) {
    return $AlertAttemptsTable(attachedDatabase, alias);
  }
}

class LocalAlertAttempt extends DataClass
    implements Insertable<LocalAlertAttempt> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;
  final String alertId;

  /// internet, sms or call.
  final String channel;

  /// supervisor or secondary.
  final String recipient;

  /// sent, delivered, failed or not_available.
  final String status;

  /// automatic (a receipt or SMS report), manual (the LHW said so) or null.
  final String? confirmation;
  final DateTime attemptedAt;
  const LocalAlertAttempt({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    required this.alertId,
    required this.channel,
    required this.recipient,
    required this.status,
    this.confirmation,
    required this.attemptedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    map['alert_id'] = Variable<String>(alertId);
    map['channel'] = Variable<String>(channel);
    map['recipient'] = Variable<String>(recipient);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || confirmation != null) {
      map['confirmation'] = Variable<String>(confirmation);
    }
    map['attempted_at'] = Variable<DateTime>(attemptedAt);
    return map;
  }

  AlertAttemptsCompanion toCompanion(bool nullToAbsent) {
    return AlertAttemptsCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      alertId: Value(alertId),
      channel: Value(channel),
      recipient: Value(recipient),
      status: Value(status),
      confirmation: confirmation == null && nullToAbsent
          ? const Value.absent()
          : Value(confirmation),
      attemptedAt: Value(attemptedAt),
    );
  }

  factory LocalAlertAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAlertAttempt(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      alertId: serializer.fromJson<String>(json['alertId']),
      channel: serializer.fromJson<String>(json['channel']),
      recipient: serializer.fromJson<String>(json['recipient']),
      status: serializer.fromJson<String>(json['status']),
      confirmation: serializer.fromJson<String?>(json['confirmation']),
      attemptedAt: serializer.fromJson<DateTime>(json['attemptedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'alertId': serializer.toJson<String>(alertId),
      'channel': serializer.toJson<String>(channel),
      'recipient': serializer.toJson<String>(recipient),
      'status': serializer.toJson<String>(status),
      'confirmation': serializer.toJson<String?>(confirmation),
      'attemptedAt': serializer.toJson<DateTime>(attemptedAt),
    };
  }

  LocalAlertAttempt copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    String? alertId,
    String? channel,
    String? recipient,
    String? status,
    Value<String?> confirmation = const Value.absent(),
    DateTime? attemptedAt,
  }) => LocalAlertAttempt(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    alertId: alertId ?? this.alertId,
    channel: channel ?? this.channel,
    recipient: recipient ?? this.recipient,
    status: status ?? this.status,
    confirmation: confirmation.present ? confirmation.value : this.confirmation,
    attemptedAt: attemptedAt ?? this.attemptedAt,
  );
  LocalAlertAttempt copyWithCompanion(AlertAttemptsCompanion data) {
    return LocalAlertAttempt(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      alertId: data.alertId.present ? data.alertId.value : this.alertId,
      channel: data.channel.present ? data.channel.value : this.channel,
      recipient: data.recipient.present ? data.recipient.value : this.recipient,
      status: data.status.present ? data.status.value : this.status,
      confirmation: data.confirmation.present
          ? data.confirmation.value
          : this.confirmation,
      attemptedAt: data.attemptedAt.present
          ? data.attemptedAt.value
          : this.attemptedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAlertAttempt(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('alertId: $alertId, ')
          ..write('channel: $channel, ')
          ..write('recipient: $recipient, ')
          ..write('status: $status, ')
          ..write('confirmation: $confirmation, ')
          ..write('attemptedAt: $attemptedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    alertId,
    channel,
    recipient,
    status,
    confirmation,
    attemptedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAlertAttempt &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.alertId == this.alertId &&
          other.channel == this.channel &&
          other.recipient == this.recipient &&
          other.status == this.status &&
          other.confirmation == this.confirmation &&
          other.attemptedAt == this.attemptedAt);
}

class AlertAttemptsCompanion extends UpdateCompanion<LocalAlertAttempt> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String> alertId;
  final Value<String> channel;
  final Value<String> recipient;
  final Value<String> status;
  final Value<String?> confirmation;
  final Value<DateTime> attemptedAt;
  final Value<int> rowid;
  const AlertAttemptsCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.alertId = const Value.absent(),
    this.channel = const Value.absent(),
    this.recipient = const Value.absent(),
    this.status = const Value.absent(),
    this.confirmation = const Value.absent(),
    this.attemptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlertAttemptsCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    required String alertId,
    required String channel,
    required String recipient,
    required String status,
    this.confirmation = const Value.absent(),
    required DateTime attemptedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       alertId = Value(alertId),
       channel = Value(channel),
       recipient = Value(recipient),
       status = Value(status),
       attemptedAt = Value(attemptedAt);
  static Insertable<LocalAlertAttempt> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? alertId,
    Expression<String>? channel,
    Expression<String>? recipient,
    Expression<String>? status,
    Expression<String>? confirmation,
    Expression<DateTime>? attemptedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (alertId != null) 'alert_id': alertId,
      if (channel != null) 'channel': channel,
      if (recipient != null) 'recipient': recipient,
      if (status != null) 'status': status,
      if (confirmation != null) 'confirmation': confirmation,
      if (attemptedAt != null) 'attempted_at': attemptedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlertAttemptsCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String>? alertId,
    Value<String>? channel,
    Value<String>? recipient,
    Value<String>? status,
    Value<String?>? confirmation,
    Value<DateTime>? attemptedAt,
    Value<int>? rowid,
  }) {
    return AlertAttemptsCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      alertId: alertId ?? this.alertId,
      channel: channel ?? this.channel,
      recipient: recipient ?? this.recipient,
      status: status ?? this.status,
      confirmation: confirmation ?? this.confirmation,
      attemptedAt: attemptedAt ?? this.attemptedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (alertId.present) {
      map['alert_id'] = Variable<String>(alertId.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (recipient.present) {
      map['recipient'] = Variable<String>(recipient.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (confirmation.present) {
      map['confirmation'] = Variable<String>(confirmation.value);
    }
    if (attemptedAt.present) {
      map['attempted_at'] = Variable<DateTime>(attemptedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('alertId: $alertId, ')
          ..write('channel: $channel, ')
          ..write('recipient: $recipient, ')
          ..write('status: $status, ')
          ..write('confirmation: $confirmation, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlertAcknowledgementsTable extends AlertAcknowledgements
    with TableInfo<$AlertAcknowledgementsTable, LocalAlertAcknowledgement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertAcknowledgementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdOnDeviceMeta = const VerificationMeta(
    'createdOnDevice',
  );
  @override
  late final GeneratedColumn<DateTime> createdOnDevice =
      GeneratedColumn<DateTime>(
        'created_on_device',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictIdMeta = const VerificationMeta(
    'conflictId',
  );
  @override
  late final GeneratedColumn<String> conflictId = GeneratedColumn<String>(
    'conflict_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertIdMeta = const VerificationMeta(
    'alertId',
  );
  @override
  late final GeneratedColumn<String> alertId = GeneratedColumn<String>(
    'alert_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acknowledgedAtMeta = const VerificationMeta(
    'acknowledgedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acknowledgedAt =
      GeneratedColumn<DateTime>(
        'acknowledged_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    alertId,
    method,
    acknowledgedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_acknowledgements';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalAlertAcknowledgement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_on_device')) {
      context.handle(
        _createdOnDeviceMeta,
        createdOnDevice.isAcceptableOrUnknown(
          data['created_on_device']!,
          _createdOnDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdOnDeviceMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('conflict_id')) {
      context.handle(
        _conflictIdMeta,
        conflictId.isAcceptableOrUnknown(data['conflict_id']!, _conflictIdMeta),
      );
    }
    if (data.containsKey('alert_id')) {
      context.handle(
        _alertIdMeta,
        alertId.isAcceptableOrUnknown(data['alert_id']!, _alertIdMeta),
      );
    } else if (isInserting) {
      context.missing(_alertIdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('acknowledged_at')) {
      context.handle(
        _acknowledgedAtMeta,
        acknowledgedAt.isAcceptableOrUnknown(
          data['acknowledged_at']!,
          _acknowledgedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_acknowledgedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalAlertAcknowledgement map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAlertAcknowledgement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdOnDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_on_device'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      conflictId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_id'],
      ),
      alertId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      acknowledgedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}acknowledged_at'],
      )!,
    );
  }

  @override
  $AlertAcknowledgementsTable createAlias(String alias) {
    return $AlertAcknowledgementsTable(attachedDatabase, alias);
  }
}

class LocalAlertAcknowledgement extends DataClass
    implements Insertable<LocalAlertAcknowledgement> {
  final String id;
  final int? serverSeq;
  final String? areaId;
  final String? createdBy;
  final DateTime createdOnDevice;
  final DateTime? deletedAt;
  final int? version;
  final String? conflictId;
  final String alertId;

  /// dashboard, app or supervisor_reached.
  final String method;
  final DateTime acknowledgedAt;
  const LocalAlertAcknowledgement({
    required this.id,
    this.serverSeq,
    this.areaId,
    this.createdBy,
    required this.createdOnDevice,
    this.deletedAt,
    this.version,
    this.conflictId,
    required this.alertId,
    required this.method,
    required this.acknowledgedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_on_device'] = Variable<DateTime>(createdOnDevice);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    if (!nullToAbsent || conflictId != null) {
      map['conflict_id'] = Variable<String>(conflictId);
    }
    map['alert_id'] = Variable<String>(alertId);
    map['method'] = Variable<String>(method);
    map['acknowledged_at'] = Variable<DateTime>(acknowledgedAt);
    return map;
  }

  AlertAcknowledgementsCompanion toCompanion(bool nullToAbsent) {
    return AlertAcknowledgementsCompanion(
      id: Value(id),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdOnDevice: Value(createdOnDevice),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      conflictId: conflictId == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictId),
      alertId: Value(alertId),
      method: Value(method),
      acknowledgedAt: Value(acknowledgedAt),
    );
  }

  factory LocalAlertAcknowledgement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAlertAcknowledgement(
      id: serializer.fromJson<String>(json['id']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdOnDevice: serializer.fromJson<DateTime>(json['createdOnDevice']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      version: serializer.fromJson<int?>(json['version']),
      conflictId: serializer.fromJson<String?>(json['conflictId']),
      alertId: serializer.fromJson<String>(json['alertId']),
      method: serializer.fromJson<String>(json['method']),
      acknowledgedAt: serializer.fromJson<DateTime>(json['acknowledgedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'areaId': serializer.toJson<String?>(areaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdOnDevice': serializer.toJson<DateTime>(createdOnDevice),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'version': serializer.toJson<int?>(version),
      'conflictId': serializer.toJson<String?>(conflictId),
      'alertId': serializer.toJson<String>(alertId),
      'method': serializer.toJson<String>(method),
      'acknowledgedAt': serializer.toJson<DateTime>(acknowledgedAt),
    };
  }

  LocalAlertAcknowledgement copyWith({
    String? id,
    Value<int?> serverSeq = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? createdOnDevice,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<int?> version = const Value.absent(),
    Value<String?> conflictId = const Value.absent(),
    String? alertId,
    String? method,
    DateTime? acknowledgedAt,
  }) => LocalAlertAcknowledgement(
    id: id ?? this.id,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    areaId: areaId.present ? areaId.value : this.areaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdOnDevice: createdOnDevice ?? this.createdOnDevice,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    version: version.present ? version.value : this.version,
    conflictId: conflictId.present ? conflictId.value : this.conflictId,
    alertId: alertId ?? this.alertId,
    method: method ?? this.method,
    acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
  );
  LocalAlertAcknowledgement copyWithCompanion(
    AlertAcknowledgementsCompanion data,
  ) {
    return LocalAlertAcknowledgement(
      id: data.id.present ? data.id.value : this.id,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdOnDevice: data.createdOnDevice.present
          ? data.createdOnDevice.value
          : this.createdOnDevice,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      version: data.version.present ? data.version.value : this.version,
      conflictId: data.conflictId.present
          ? data.conflictId.value
          : this.conflictId,
      alertId: data.alertId.present ? data.alertId.value : this.alertId,
      method: data.method.present ? data.method.value : this.method,
      acknowledgedAt: data.acknowledgedAt.present
          ? data.acknowledgedAt.value
          : this.acknowledgedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAlertAcknowledgement(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('alertId: $alertId, ')
          ..write('method: $method, ')
          ..write('acknowledgedAt: $acknowledgedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverSeq,
    areaId,
    createdBy,
    createdOnDevice,
    deletedAt,
    version,
    conflictId,
    alertId,
    method,
    acknowledgedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAlertAcknowledgement &&
          other.id == this.id &&
          other.serverSeq == this.serverSeq &&
          other.areaId == this.areaId &&
          other.createdBy == this.createdBy &&
          other.createdOnDevice == this.createdOnDevice &&
          other.deletedAt == this.deletedAt &&
          other.version == this.version &&
          other.conflictId == this.conflictId &&
          other.alertId == this.alertId &&
          other.method == this.method &&
          other.acknowledgedAt == this.acknowledgedAt);
}

class AlertAcknowledgementsCompanion
    extends UpdateCompanion<LocalAlertAcknowledgement> {
  final Value<String> id;
  final Value<int?> serverSeq;
  final Value<String?> areaId;
  final Value<String?> createdBy;
  final Value<DateTime> createdOnDevice;
  final Value<DateTime?> deletedAt;
  final Value<int?> version;
  final Value<String?> conflictId;
  final Value<String> alertId;
  final Value<String> method;
  final Value<DateTime> acknowledgedAt;
  final Value<int> rowid;
  const AlertAcknowledgementsCompanion({
    this.id = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdOnDevice = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    this.alertId = const Value.absent(),
    this.method = const Value.absent(),
    this.acknowledgedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlertAcknowledgementsCompanion.insert({
    required String id,
    this.serverSeq = const Value.absent(),
    this.areaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime createdOnDevice,
    this.deletedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.conflictId = const Value.absent(),
    required String alertId,
    required String method,
    required DateTime acknowledgedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdOnDevice = Value(createdOnDevice),
       alertId = Value(alertId),
       method = Value(method),
       acknowledgedAt = Value(acknowledgedAt);
  static Insertable<LocalAlertAcknowledgement> custom({
    Expression<String>? id,
    Expression<int>? serverSeq,
    Expression<String>? areaId,
    Expression<String>? createdBy,
    Expression<DateTime>? createdOnDevice,
    Expression<DateTime>? deletedAt,
    Expression<int>? version,
    Expression<String>? conflictId,
    Expression<String>? alertId,
    Expression<String>? method,
    Expression<DateTime>? acknowledgedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (areaId != null) 'area_id': areaId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdOnDevice != null) 'created_on_device': createdOnDevice,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (version != null) 'version': version,
      if (conflictId != null) 'conflict_id': conflictId,
      if (alertId != null) 'alert_id': alertId,
      if (method != null) 'method': method,
      if (acknowledgedAt != null) 'acknowledged_at': acknowledgedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlertAcknowledgementsCompanion copyWith({
    Value<String>? id,
    Value<int?>? serverSeq,
    Value<String?>? areaId,
    Value<String?>? createdBy,
    Value<DateTime>? createdOnDevice,
    Value<DateTime?>? deletedAt,
    Value<int?>? version,
    Value<String?>? conflictId,
    Value<String>? alertId,
    Value<String>? method,
    Value<DateTime>? acknowledgedAt,
    Value<int>? rowid,
  }) {
    return AlertAcknowledgementsCompanion(
      id: id ?? this.id,
      serverSeq: serverSeq ?? this.serverSeq,
      areaId: areaId ?? this.areaId,
      createdBy: createdBy ?? this.createdBy,
      createdOnDevice: createdOnDevice ?? this.createdOnDevice,
      deletedAt: deletedAt ?? this.deletedAt,
      version: version ?? this.version,
      conflictId: conflictId ?? this.conflictId,
      alertId: alertId ?? this.alertId,
      method: method ?? this.method,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdOnDevice.present) {
      map['created_on_device'] = Variable<DateTime>(createdOnDevice.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (conflictId.present) {
      map['conflict_id'] = Variable<String>(conflictId.value);
    }
    if (alertId.present) {
      map['alert_id'] = Variable<String>(alertId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (acknowledgedAt.present) {
      map['acknowledged_at'] = Variable<DateTime>(acknowledgedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertAcknowledgementsCompanion(')
          ..write('id: $id, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('areaId: $areaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdOnDevice: $createdOnDevice, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('version: $version, ')
          ..write('conflictId: $conflictId, ')
          ..write('alertId: $alertId, ')
          ..write('method: $method, ')
          ..write('acknowledgedAt: $acknowledgedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReportImagesTable extends ReportImages
    with TableInfo<$ReportImagesTable, ReportImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReportImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jpegMeta = const VerificationMeta('jpeg');
  @override
  late final GeneratedColumn<Uint8List> jpeg = GeneratedColumn<Uint8List>(
    'jpeg',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadedMeta = const VerificationMeta(
    'uploaded',
  );
  @override
  late final GeneratedColumn<bool> uploaded = GeneratedColumn<bool>(
    'uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [documentId, jpeg, uploaded];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'report_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReportImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('jpeg')) {
      context.handle(
        _jpegMeta,
        jpeg.isAcceptableOrUnknown(data['jpeg']!, _jpegMeta),
      );
    } else if (isInserting) {
      context.missing(_jpegMeta);
    }
    if (data.containsKey('uploaded')) {
      context.handle(
        _uploadedMeta,
        uploaded.isAcceptableOrUnknown(data['uploaded']!, _uploadedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentId};
  @override
  ReportImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReportImage(
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      jpeg: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}jpeg'],
      )!,
      uploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uploaded'],
      )!,
    );
  }

  @override
  $ReportImagesTable createAlias(String alias) {
    return $ReportImagesTable(attachedDatabase, alias);
  }
}

class ReportImage extends DataClass implements Insertable<ReportImage> {
  final String documentId;
  final Uint8List jpeg;
  final bool uploaded;
  const ReportImage({
    required this.documentId,
    required this.jpeg,
    required this.uploaded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_id'] = Variable<String>(documentId);
    map['jpeg'] = Variable<Uint8List>(jpeg);
    map['uploaded'] = Variable<bool>(uploaded);
    return map;
  }

  ReportImagesCompanion toCompanion(bool nullToAbsent) {
    return ReportImagesCompanion(
      documentId: Value(documentId),
      jpeg: Value(jpeg),
      uploaded: Value(uploaded),
    );
  }

  factory ReportImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReportImage(
      documentId: serializer.fromJson<String>(json['documentId']),
      jpeg: serializer.fromJson<Uint8List>(json['jpeg']),
      uploaded: serializer.fromJson<bool>(json['uploaded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentId': serializer.toJson<String>(documentId),
      'jpeg': serializer.toJson<Uint8List>(jpeg),
      'uploaded': serializer.toJson<bool>(uploaded),
    };
  }

  ReportImage copyWith({String? documentId, Uint8List? jpeg, bool? uploaded}) =>
      ReportImage(
        documentId: documentId ?? this.documentId,
        jpeg: jpeg ?? this.jpeg,
        uploaded: uploaded ?? this.uploaded,
      );
  ReportImage copyWithCompanion(ReportImagesCompanion data) {
    return ReportImage(
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      jpeg: data.jpeg.present ? data.jpeg.value : this.jpeg,
      uploaded: data.uploaded.present ? data.uploaded.value : this.uploaded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReportImage(')
          ..write('documentId: $documentId, ')
          ..write('jpeg: $jpeg, ')
          ..write('uploaded: $uploaded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(documentId, $driftBlobEquality.hash(jpeg), uploaded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReportImage &&
          other.documentId == this.documentId &&
          $driftBlobEquality.equals(other.jpeg, this.jpeg) &&
          other.uploaded == this.uploaded);
}

class ReportImagesCompanion extends UpdateCompanion<ReportImage> {
  final Value<String> documentId;
  final Value<Uint8List> jpeg;
  final Value<bool> uploaded;
  final Value<int> rowid;
  const ReportImagesCompanion({
    this.documentId = const Value.absent(),
    this.jpeg = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReportImagesCompanion.insert({
    required String documentId,
    required Uint8List jpeg,
    this.uploaded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : documentId = Value(documentId),
       jpeg = Value(jpeg);
  static Insertable<ReportImage> custom({
    Expression<String>? documentId,
    Expression<Uint8List>? jpeg,
    Expression<bool>? uploaded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (documentId != null) 'document_id': documentId,
      if (jpeg != null) 'jpeg': jpeg,
      if (uploaded != null) 'uploaded': uploaded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReportImagesCompanion copyWith({
    Value<String>? documentId,
    Value<Uint8List>? jpeg,
    Value<bool>? uploaded,
    Value<int>? rowid,
  }) {
    return ReportImagesCompanion(
      documentId: documentId ?? this.documentId,
      jpeg: jpeg ?? this.jpeg,
      uploaded: uploaded ?? this.uploaded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (jpeg.present) {
      map['jpeg'] = Variable<Uint8List>(jpeg.value);
    }
    if (uploaded.present) {
      map['uploaded'] = Variable<bool>(uploaded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReportImagesCompanion(')
          ..write('documentId: $documentId, ')
          ..write('jpeg: $jpeg, ')
          ..write('uploaded: $uploaded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entityTableMeta = const VerificationMeta(
    'entityTable',
  );
  @override
  late final GeneratedColumn<String> entityTable = GeneratedColumn<String>(
    'entity_table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityTable,
    recordId,
    payload,
    priority,
    attempts,
    lastError,
    queuedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_table')) {
      context.handle(
        _entityTableMeta,
        entityTable.isAcceptableOrUnknown(
          data['entity_table']!,
          _entityTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_entityTableMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {entityTable, recordId},
  ];
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entityTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_table'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int id;

  /// Server table name, for example `households`.
  final String entityTable;
  final String recordId;

  /// The record as it is pushed (JSON), see `docs/openapi.yaml` SyncPushRequest.
  final String payload;

  /// Higher goes first: an emergency alert and the records it needs (M5 FE-4).
  final int priority;
  final int attempts;

  /// Set when the server refused the record; it is then no longer pushed.
  final String? lastError;
  final DateTime queuedAt;
  const OutboxEntry({
    required this.id,
    required this.entityTable,
    required this.recordId,
    required this.payload,
    required this.priority,
    required this.attempts,
    this.lastError,
    required this.queuedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_table'] = Variable<String>(entityTable);
    map['record_id'] = Variable<String>(recordId);
    map['payload'] = Variable<String>(payload);
    map['priority'] = Variable<int>(priority);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['queued_at'] = Variable<DateTime>(queuedAt);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      entityTable: Value(entityTable),
      recordId: Value(recordId),
      payload: Value(payload),
      priority: Value(priority),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      queuedAt: Value(queuedAt),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      entityTable: serializer.fromJson<String>(json['entityTable']),
      recordId: serializer.fromJson<String>(json['recordId']),
      payload: serializer.fromJson<String>(json['payload']),
      priority: serializer.fromJson<int>(json['priority']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityTable': serializer.toJson<String>(entityTable),
      'recordId': serializer.toJson<String>(recordId),
      'payload': serializer.toJson<String>(payload),
      'priority': serializer.toJson<int>(priority),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
    };
  }

  OutboxEntry copyWith({
    int? id,
    String? entityTable,
    String? recordId,
    String? payload,
    int? priority,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    DateTime? queuedAt,
  }) => OutboxEntry(
    id: id ?? this.id,
    entityTable: entityTable ?? this.entityTable,
    recordId: recordId ?? this.recordId,
    payload: payload ?? this.payload,
    priority: priority ?? this.priority,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    queuedAt: queuedAt ?? this.queuedAt,
  );
  OutboxEntry copyWithCompanion(OutboxCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      entityTable: data.entityTable.present
          ? data.entityTable.value
          : this.entityTable,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      payload: data.payload.present ? data.payload.value : this.payload,
      priority: data.priority.present ? data.priority.value : this.priority,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('entityTable: $entityTable, ')
          ..write('recordId: $recordId, ')
          ..write('payload: $payload, ')
          ..write('priority: $priority, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityTable,
    recordId,
    payload,
    priority,
    attempts,
    lastError,
    queuedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.entityTable == this.entityTable &&
          other.recordId == this.recordId &&
          other.payload == this.payload &&
          other.priority == this.priority &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.queuedAt == this.queuedAt);
}

class OutboxCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> id;
  final Value<String> entityTable;
  final Value<String> recordId;
  final Value<String> payload;
  final Value<int> priority;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> queuedAt;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.entityTable = const Value.absent(),
    this.recordId = const Value.absent(),
    this.payload = const Value.absent(),
    this.priority = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.queuedAt = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String entityTable,
    required String recordId,
    required String payload,
    this.priority = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime queuedAt,
  }) : entityTable = Value(entityTable),
       recordId = Value(recordId),
       payload = Value(payload),
       queuedAt = Value(queuedAt);
  static Insertable<OutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? entityTable,
    Expression<String>? recordId,
    Expression<String>? payload,
    Expression<int>? priority,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? queuedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityTable != null) 'entity_table': entityTable,
      if (recordId != null) 'record_id': recordId,
      if (payload != null) 'payload': payload,
      if (priority != null) 'priority': priority,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (queuedAt != null) 'queued_at': queuedAt,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? entityTable,
    Value<String>? recordId,
    Value<String>? payload,
    Value<int>? priority,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime>? queuedAt,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      entityTable: entityTable ?? this.entityTable,
      recordId: recordId ?? this.recordId,
      payload: payload ?? this.payload,
      priority: priority ?? this.priority,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      queuedAt: queuedAt ?? this.queuedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityTable.present) {
      map['entity_table'] = Variable<String>(entityTable.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('entityTable: $entityTable, ')
          ..write('recordId: $recordId, ')
          ..write('payload: $payload, ')
          ..write('priority: $priority, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateData extends DataClass implements Insertable<SyncStateData> {
  final String key;
  final String value;
  const SyncStateData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(key: Value(key), value: Value(value));
  }

  factory SyncStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncStateData copyWith({String? key, String? value}) =>
      SyncStateData(key: key ?? this.key, value: value ?? this.value);
  SyncStateData copyWithCompanion(SyncStateCompanion data) {
    return SyncStateData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateData &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SyncStateData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SyncStateCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HouseholdsTable households = $HouseholdsTable(this);
  late final $WomenTable women = $WomenTable(this);
  late final $PregnanciesTable pregnancies = $PregnanciesTable(this);
  late final $ObstetricHistoryTable obstetricHistory = $ObstetricHistoryTable(
    this,
  );
  late final $VisitsTable visits = $VisitsTable(this);
  late final $RiskAssessmentsTable riskAssessments = $RiskAssessmentsTable(
    this,
  );
  late final $RiskFlagsTable riskFlags = $RiskFlagsTable(this);
  late final $ReferralsTable referrals = $ReferralsTable(this);
  late final $EmergencyAlertsTable emergencyAlerts = $EmergencyAlertsTable(
    this,
  );
  late final $AlertAttemptsTable alertAttempts = $AlertAttemptsTable(this);
  late final $AlertAcknowledgementsTable alertAcknowledgements =
      $AlertAcknowledgementsTable(this);
  late final $ReportImagesTable reportImages = $ReportImagesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    households,
    women,
    pregnancies,
    obstetricHistory,
    visits,
    riskAssessments,
    riskFlags,
    referrals,
    emergencyAlerts,
    alertAttempts,
    alertAcknowledgements,
    reportImages,
    outbox,
    syncState,
  ];
}

typedef $$HouseholdsTableCreateCompanionBuilder = HouseholdsCompanion Function({
  required String id,
  Value<int?> serverSeq,
  Value<String?> householdNumber,
  Value<String?> address,
  Value<String?> village,
  Value<double?> latitude,
  Value<double?> longitude,
  required DateTime createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String?> conflictId,
  Value<String?> areaId,
  Value<String?> createdBy,
  Value<int> rowid,
});
typedef $$HouseholdsTableUpdateCompanionBuilder = HouseholdsCompanion Function({
  Value<String> id,
  Value<int?> serverSeq,
  Value<String?> householdNumber,
  Value<String?> address,
  Value<String?> village,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<DateTime> createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String?> conflictId,
  Value<String?> areaId,
  Value<String?> createdBy,
  Value<int> rowid,
});

class $$HouseholdsTableFilterComposer
    extends Composer<_$AppDatabase, $HouseholdsTable> {
  $$HouseholdsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get householdNumber => $composableBuilder(
    column: $table.householdNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get village => $composableBuilder(
    column: $table.village,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HouseholdsTableOrderingComposer
    extends Composer<_$AppDatabase, $HouseholdsTable> {
  $$HouseholdsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get householdNumber => $composableBuilder(
    column: $table.householdNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get village => $composableBuilder(
    column: $table.village,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HouseholdsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HouseholdsTable> {
  $$HouseholdsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get householdNumber => $composableBuilder(
    column: $table.householdNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get village =>
      $composableBuilder(column: $table.village, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);
}

class $$HouseholdsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HouseholdsTable,
          LocalHousehold,
          $$HouseholdsTableFilterComposer,
          $$HouseholdsTableOrderingComposer,
          $$HouseholdsTableAnnotationComposer,
          $$HouseholdsTableCreateCompanionBuilder,
          $$HouseholdsTableUpdateCompanionBuilder,
          (
            LocalHousehold,
            BaseReferences<_$AppDatabase, $HouseholdsTable, LocalHousehold>,
          ),
          LocalHousehold,
          PrefetchHooks Function()
        > {
  $$HouseholdsTableTableManager(_$AppDatabase db, $HouseholdsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HouseholdsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HouseholdsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HouseholdsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> householdNumber = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> village = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HouseholdsCompanion(
                id: id,
                serverSeq: serverSeq,
                householdNumber: householdNumber,
                address: address,
                village: village,
                latitude: latitude,
                longitude: longitude,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                areaId: areaId,
                createdBy: createdBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> householdNumber = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> village = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HouseholdsCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                householdNumber: householdNumber,
                address: address,
                village: village,
                latitude: latitude,
                longitude: longitude,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                areaId: areaId,
                createdBy: createdBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HouseholdsTable, LocalHousehold>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HouseholdsTable,
                    LocalHousehold
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HouseholdsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HouseholdsTable,
      LocalHousehold,
      $$HouseholdsTableFilterComposer,
      $$HouseholdsTableOrderingComposer,
      $$HouseholdsTableAnnotationComposer,
      $$HouseholdsTableCreateCompanionBuilder,
      $$HouseholdsTableUpdateCompanionBuilder,
      (
        LocalHousehold,
        BaseReferences<_$AppDatabase, $HouseholdsTable, LocalHousehold>,
      ),
      LocalHousehold,
      PrefetchHooks Function()
    >;
typedef $$WomenTableCreateCompanionBuilder = WomenCompanion Function({
  required String id,
  Value<int?> serverSeq,
  Value<String?> areaId,
  Value<String?> createdBy,
  required DateTime createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String?> conflictId,
  required String householdId,
  required String patientCode,
  required String name,
  Value<int?> age,
  Value<String?> husbandName,
  Value<String?> contactNumber,
  Value<int> rowid,
});
typedef $$WomenTableUpdateCompanionBuilder = WomenCompanion Function({
  Value<String> id,
  Value<int?> serverSeq,
  Value<String?> areaId,
  Value<String?> createdBy,
  Value<DateTime> createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String?> conflictId,
  Value<String> householdId,
  Value<String> patientCode,
  Value<String> name,
  Value<int?> age,
  Value<String?> husbandName,
  Value<String?> contactNumber,
  Value<int> rowid,
});

class $$WomenTableFilterComposer extends Composer<_$AppDatabase, $WomenTable> {
  $$WomenTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientCode => $composableBuilder(
    column: $table.patientCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get husbandName => $composableBuilder(
    column: $table.husbandName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactNumber => $composableBuilder(
    column: $table.contactNumber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WomenTableOrderingComposer
    extends Composer<_$AppDatabase, $WomenTable> {
  $$WomenTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientCode => $composableBuilder(
    column: $table.patientCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get husbandName => $composableBuilder(
    column: $table.husbandName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactNumber => $composableBuilder(
    column: $table.contactNumber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WomenTableAnnotationComposer
    extends Composer<_$AppDatabase, $WomenTable> {
  $$WomenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patientCode => $composableBuilder(
    column: $table.patientCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get husbandName => $composableBuilder(
    column: $table.husbandName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contactNumber => $composableBuilder(
    column: $table.contactNumber,
    builder: (column) => column,
  );
}

class $$WomenTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WomenTable,
          LocalWoman,
          $$WomenTableFilterComposer,
          $$WomenTableOrderingComposer,
          $$WomenTableAnnotationComposer,
          $$WomenTableCreateCompanionBuilder,
          $$WomenTableUpdateCompanionBuilder,
          (LocalWoman, BaseReferences<_$AppDatabase, $WomenTable, LocalWoman>),
          LocalWoman,
          PrefetchHooks Function()
        > {
  $$WomenTableTableManager(_$AppDatabase db, $WomenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WomenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WomenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WomenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> patientCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> age = const Value.absent(),
                Value<String?> husbandName = const Value.absent(),
                Value<String?> contactNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WomenCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                householdId: householdId,
                patientCode: patientCode,
                name: name,
                age: age,
                husbandName: husbandName,
                contactNumber: contactNumber,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                required String householdId,
                required String patientCode,
                required String name,
                Value<int?> age = const Value.absent(),
                Value<String?> husbandName = const Value.absent(),
                Value<String?> contactNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WomenCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                householdId: householdId,
                patientCode: patientCode,
                name: name,
                age: age,
                husbandName: husbandName,
                contactNumber: contactNumber,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WomenTable, LocalWoman>(table),
                  BaseReferences<_$AppDatabase, $WomenTable, LocalWoman>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WomenTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WomenTable,
      LocalWoman,
      $$WomenTableFilterComposer,
      $$WomenTableOrderingComposer,
      $$WomenTableAnnotationComposer,
      $$WomenTableCreateCompanionBuilder,
      $$WomenTableUpdateCompanionBuilder,
      (LocalWoman, BaseReferences<_$AppDatabase, $WomenTable, LocalWoman>),
      LocalWoman,
      PrefetchHooks Function()
    >;
typedef $$PregnanciesTableCreateCompanionBuilder =
    PregnanciesCompanion Function({
      required String id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      required DateTime createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      required String womanId,
      required String registeredOn,
      required int pregnancyMonthAtRegistration,
      Value<String> status,
      Value<String?> closedOn,
      Value<String?> lmpDate,
      Value<String?> reportedEdd,
      Value<String?> estimatedDeliveryDate,
      Value<String?> eddBasis,
      Value<int> rowid,
    });
typedef $$PregnanciesTableUpdateCompanionBuilder =
    PregnanciesCompanion Function({
      Value<String> id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      Value<DateTime> createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      Value<String> womanId,
      Value<String> registeredOn,
      Value<int> pregnancyMonthAtRegistration,
      Value<String> status,
      Value<String?> closedOn,
      Value<String?> lmpDate,
      Value<String?> reportedEdd,
      Value<String?> estimatedDeliveryDate,
      Value<String?> eddBasis,
      Value<int> rowid,
    });

class $$PregnanciesTableFilterComposer
    extends Composer<_$AppDatabase, $PregnanciesTable> {
  $$PregnanciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get womanId => $composableBuilder(
    column: $table.womanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registeredOn => $composableBuilder(
    column: $table.registeredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pregnancyMonthAtRegistration => $composableBuilder(
    column: $table.pregnancyMonthAtRegistration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closedOn => $composableBuilder(
    column: $table.closedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lmpDate => $composableBuilder(
    column: $table.lmpDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportedEdd => $composableBuilder(
    column: $table.reportedEdd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estimatedDeliveryDate => $composableBuilder(
    column: $table.estimatedDeliveryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eddBasis => $composableBuilder(
    column: $table.eddBasis,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PregnanciesTableOrderingComposer
    extends Composer<_$AppDatabase, $PregnanciesTable> {
  $$PregnanciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get womanId => $composableBuilder(
    column: $table.womanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registeredOn => $composableBuilder(
    column: $table.registeredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pregnancyMonthAtRegistration => $composableBuilder(
    column: $table.pregnancyMonthAtRegistration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closedOn => $composableBuilder(
    column: $table.closedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lmpDate => $composableBuilder(
    column: $table.lmpDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportedEdd => $composableBuilder(
    column: $table.reportedEdd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estimatedDeliveryDate => $composableBuilder(
    column: $table.estimatedDeliveryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eddBasis => $composableBuilder(
    column: $table.eddBasis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PregnanciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PregnanciesTable> {
  $$PregnanciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get womanId =>
      $composableBuilder(column: $table.womanId, builder: (column) => column);

  GeneratedColumn<String> get registeredOn => $composableBuilder(
    column: $table.registeredOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pregnancyMonthAtRegistration => $composableBuilder(
    column: $table.pregnancyMonthAtRegistration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get closedOn =>
      $composableBuilder(column: $table.closedOn, builder: (column) => column);

  GeneratedColumn<String> get lmpDate =>
      $composableBuilder(column: $table.lmpDate, builder: (column) => column);

  GeneratedColumn<String> get reportedEdd => $composableBuilder(
    column: $table.reportedEdd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estimatedDeliveryDate => $composableBuilder(
    column: $table.estimatedDeliveryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eddBasis =>
      $composableBuilder(column: $table.eddBasis, builder: (column) => column);
}

class $$PregnanciesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PregnanciesTable,
          LocalPregnancy,
          $$PregnanciesTableFilterComposer,
          $$PregnanciesTableOrderingComposer,
          $$PregnanciesTableAnnotationComposer,
          $$PregnanciesTableCreateCompanionBuilder,
          $$PregnanciesTableUpdateCompanionBuilder,
          (
            LocalPregnancy,
            BaseReferences<_$AppDatabase, $PregnanciesTable, LocalPregnancy>,
          ),
          LocalPregnancy,
          PrefetchHooks Function()
        > {
  $$PregnanciesTableTableManager(_$AppDatabase db, $PregnanciesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PregnanciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PregnanciesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PregnanciesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String> womanId = const Value.absent(),
                Value<String> registeredOn = const Value.absent(),
                Value<int> pregnancyMonthAtRegistration = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> closedOn = const Value.absent(),
                Value<String?> lmpDate = const Value.absent(),
                Value<String?> reportedEdd = const Value.absent(),
                Value<String?> estimatedDeliveryDate = const Value.absent(),
                Value<String?> eddBasis = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PregnanciesCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                womanId: womanId,
                registeredOn: registeredOn,
                pregnancyMonthAtRegistration: pregnancyMonthAtRegistration,
                status: status,
                closedOn: closedOn,
                lmpDate: lmpDate,
                reportedEdd: reportedEdd,
                estimatedDeliveryDate: estimatedDeliveryDate,
                eddBasis: eddBasis,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                required String womanId,
                required String registeredOn,
                required int pregnancyMonthAtRegistration,
                Value<String> status = const Value.absent(),
                Value<String?> closedOn = const Value.absent(),
                Value<String?> lmpDate = const Value.absent(),
                Value<String?> reportedEdd = const Value.absent(),
                Value<String?> estimatedDeliveryDate = const Value.absent(),
                Value<String?> eddBasis = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PregnanciesCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                womanId: womanId,
                registeredOn: registeredOn,
                pregnancyMonthAtRegistration: pregnancyMonthAtRegistration,
                status: status,
                closedOn: closedOn,
                lmpDate: lmpDate,
                reportedEdd: reportedEdd,
                estimatedDeliveryDate: estimatedDeliveryDate,
                eddBasis: eddBasis,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PregnanciesTable, LocalPregnancy>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PregnanciesTable,
                    LocalPregnancy
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PregnanciesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PregnanciesTable,
      LocalPregnancy,
      $$PregnanciesTableFilterComposer,
      $$PregnanciesTableOrderingComposer,
      $$PregnanciesTableAnnotationComposer,
      $$PregnanciesTableCreateCompanionBuilder,
      $$PregnanciesTableUpdateCompanionBuilder,
      (
        LocalPregnancy,
        BaseReferences<_$AppDatabase, $PregnanciesTable, LocalPregnancy>,
      ),
      LocalPregnancy,
      PrefetchHooks Function()
    >;
typedef $$ObstetricHistoryTableCreateCompanionBuilder =
    ObstetricHistoryCompanion Function({
      required String id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      required DateTime createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      required String womanId,
      Value<int> previousPregnancies,
      Value<int> previousCSections,
      Value<int> stillbirths,
      Value<String?> knownConditions,
      Value<int> rowid,
    });
typedef $$ObstetricHistoryTableUpdateCompanionBuilder =
    ObstetricHistoryCompanion Function({
      Value<String> id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      Value<DateTime> createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      Value<String> womanId,
      Value<int> previousPregnancies,
      Value<int> previousCSections,
      Value<int> stillbirths,
      Value<String?> knownConditions,
      Value<int> rowid,
    });

class $$ObstetricHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ObstetricHistoryTable> {
  $$ObstetricHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get womanId => $composableBuilder(
    column: $table.womanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousPregnancies => $composableBuilder(
    column: $table.previousPregnancies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousCSections => $composableBuilder(
    column: $table.previousCSections,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stillbirths => $composableBuilder(
    column: $table.stillbirths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get knownConditions => $composableBuilder(
    column: $table.knownConditions,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ObstetricHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ObstetricHistoryTable> {
  $$ObstetricHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get womanId => $composableBuilder(
    column: $table.womanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousPregnancies => $composableBuilder(
    column: $table.previousPregnancies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousCSections => $composableBuilder(
    column: $table.previousCSections,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stillbirths => $composableBuilder(
    column: $table.stillbirths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get knownConditions => $composableBuilder(
    column: $table.knownConditions,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ObstetricHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObstetricHistoryTable> {
  $$ObstetricHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get womanId =>
      $composableBuilder(column: $table.womanId, builder: (column) => column);

  GeneratedColumn<int> get previousPregnancies => $composableBuilder(
    column: $table.previousPregnancies,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousCSections => $composableBuilder(
    column: $table.previousCSections,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stillbirths => $composableBuilder(
    column: $table.stillbirths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get knownConditions => $composableBuilder(
    column: $table.knownConditions,
    builder: (column) => column,
  );
}

class $$ObstetricHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObstetricHistoryTable,
          LocalObstetricHistory,
          $$ObstetricHistoryTableFilterComposer,
          $$ObstetricHistoryTableOrderingComposer,
          $$ObstetricHistoryTableAnnotationComposer,
          $$ObstetricHistoryTableCreateCompanionBuilder,
          $$ObstetricHistoryTableUpdateCompanionBuilder,
          (
            LocalObstetricHistory,
            BaseReferences<
              _$AppDatabase,
              $ObstetricHistoryTable,
              LocalObstetricHistory
            >,
          ),
          LocalObstetricHistory,
          PrefetchHooks Function()
        > {
  $$ObstetricHistoryTableTableManager(
    _$AppDatabase db,
    $ObstetricHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObstetricHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObstetricHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObstetricHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String> womanId = const Value.absent(),
                Value<int> previousPregnancies = const Value.absent(),
                Value<int> previousCSections = const Value.absent(),
                Value<int> stillbirths = const Value.absent(),
                Value<String?> knownConditions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObstetricHistoryCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                womanId: womanId,
                previousPregnancies: previousPregnancies,
                previousCSections: previousCSections,
                stillbirths: stillbirths,
                knownConditions: knownConditions,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                required String womanId,
                Value<int> previousPregnancies = const Value.absent(),
                Value<int> previousCSections = const Value.absent(),
                Value<int> stillbirths = const Value.absent(),
                Value<String?> knownConditions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObstetricHistoryCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                womanId: womanId,
                previousPregnancies: previousPregnancies,
                previousCSections: previousCSections,
                stillbirths: stillbirths,
                knownConditions: knownConditions,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ObstetricHistoryTable, LocalObstetricHistory>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ObstetricHistoryTable,
                    LocalObstetricHistory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ObstetricHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObstetricHistoryTable,
      LocalObstetricHistory,
      $$ObstetricHistoryTableFilterComposer,
      $$ObstetricHistoryTableOrderingComposer,
      $$ObstetricHistoryTableAnnotationComposer,
      $$ObstetricHistoryTableCreateCompanionBuilder,
      $$ObstetricHistoryTableUpdateCompanionBuilder,
      (
        LocalObstetricHistory,
        BaseReferences<
          _$AppDatabase,
          $ObstetricHistoryTable,
          LocalObstetricHistory
        >,
      ),
      LocalObstetricHistory,
      PrefetchHooks Function()
    >;
typedef $$VisitsTableCreateCompanionBuilder = VisitsCompanion Function({
  required String id,
  Value<int?> serverSeq,
  Value<String?> areaId,
  Value<String?> createdBy,
  required DateTime createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  required String pregnancyId,
  required DateTime visitedAt,
  Value<int?> systolicBpMmhg,
  Value<int?> diastolicBpMmhg,
  Value<double?> weightKg,
  Value<double?> temperatureC,
  Value<int?> pulseBpm,
  Value<double?> bloodSugarValue,
  Value<String?> bloodSugarUnit,
  Value<String?> bloodSugarMeasuredOn,
  Value<String?> bloodSugarSource,
  Value<bool?> bloodSugarFasting,
  Value<String?> fetalMovement,
  Value<bool> swelling,
  Value<bool> bleeding,
  Value<bool> fever,
  Value<String> anaemiaSigns,
  Value<bool> urineSymptoms,
  Value<bool?> convulsions,
  Value<bool?> severeHeadache,
  Value<bool?> blurredVision,
  Value<bool?> severeAbdominalPain,
  Value<bool?> fastBreathing,
  Value<bool?> feverWithWeakness,
  Value<String?> conflictId,
  Value<int> rowid,
});
typedef $$VisitsTableUpdateCompanionBuilder = VisitsCompanion Function({
  Value<String> id,
  Value<int?> serverSeq,
  Value<String?> areaId,
  Value<String?> createdBy,
  Value<DateTime> createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String> pregnancyId,
  Value<DateTime> visitedAt,
  Value<int?> systolicBpMmhg,
  Value<int?> diastolicBpMmhg,
  Value<double?> weightKg,
  Value<double?> temperatureC,
  Value<int?> pulseBpm,
  Value<double?> bloodSugarValue,
  Value<String?> bloodSugarUnit,
  Value<String?> bloodSugarMeasuredOn,
  Value<String?> bloodSugarSource,
  Value<bool?> bloodSugarFasting,
  Value<String?> fetalMovement,
  Value<bool> swelling,
  Value<bool> bleeding,
  Value<bool> fever,
  Value<String> anaemiaSigns,
  Value<bool> urineSymptoms,
  Value<bool?> convulsions,
  Value<bool?> severeHeadache,
  Value<bool?> blurredVision,
  Value<bool?> severeAbdominalPain,
  Value<bool?> fastBreathing,
  Value<bool?> feverWithWeakness,
  Value<String?> conflictId,
  Value<int> rowid,
});

class $$VisitsTableFilterComposer
    extends Composer<_$AppDatabase, $VisitsTable> {
  $$VisitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get visitedAt => $composableBuilder(
    column: $table.visitedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get systolicBpMmhg => $composableBuilder(
    column: $table.systolicBpMmhg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diastolicBpMmhg => $composableBuilder(
    column: $table.diastolicBpMmhg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseBpm => $composableBuilder(
    column: $table.pulseBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bloodSugarValue => $composableBuilder(
    column: $table.bloodSugarValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bloodSugarUnit => $composableBuilder(
    column: $table.bloodSugarUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bloodSugarMeasuredOn => $composableBuilder(
    column: $table.bloodSugarMeasuredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bloodSugarSource => $composableBuilder(
    column: $table.bloodSugarSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bloodSugarFasting => $composableBuilder(
    column: $table.bloodSugarFasting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fetalMovement => $composableBuilder(
    column: $table.fetalMovement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get swelling => $composableBuilder(
    column: $table.swelling,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bleeding => $composableBuilder(
    column: $table.bleeding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fever => $composableBuilder(
    column: $table.fever,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anaemiaSigns => $composableBuilder(
    column: $table.anaemiaSigns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get urineSymptoms => $composableBuilder(
    column: $table.urineSymptoms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get convulsions => $composableBuilder(
    column: $table.convulsions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get severeHeadache => $composableBuilder(
    column: $table.severeHeadache,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blurredVision => $composableBuilder(
    column: $table.blurredVision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get severeAbdominalPain => $composableBuilder(
    column: $table.severeAbdominalPain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fastBreathing => $composableBuilder(
    column: $table.fastBreathing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get feverWithWeakness => $composableBuilder(
    column: $table.feverWithWeakness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VisitsTableOrderingComposer
    extends Composer<_$AppDatabase, $VisitsTable> {
  $$VisitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get visitedAt => $composableBuilder(
    column: $table.visitedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get systolicBpMmhg => $composableBuilder(
    column: $table.systolicBpMmhg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diastolicBpMmhg => $composableBuilder(
    column: $table.diastolicBpMmhg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseBpm => $composableBuilder(
    column: $table.pulseBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bloodSugarValue => $composableBuilder(
    column: $table.bloodSugarValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bloodSugarUnit => $composableBuilder(
    column: $table.bloodSugarUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bloodSugarMeasuredOn => $composableBuilder(
    column: $table.bloodSugarMeasuredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bloodSugarSource => $composableBuilder(
    column: $table.bloodSugarSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bloodSugarFasting => $composableBuilder(
    column: $table.bloodSugarFasting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fetalMovement => $composableBuilder(
    column: $table.fetalMovement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get swelling => $composableBuilder(
    column: $table.swelling,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bleeding => $composableBuilder(
    column: $table.bleeding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fever => $composableBuilder(
    column: $table.fever,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anaemiaSigns => $composableBuilder(
    column: $table.anaemiaSigns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get urineSymptoms => $composableBuilder(
    column: $table.urineSymptoms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get convulsions => $composableBuilder(
    column: $table.convulsions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get severeHeadache => $composableBuilder(
    column: $table.severeHeadache,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blurredVision => $composableBuilder(
    column: $table.blurredVision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get severeAbdominalPain => $composableBuilder(
    column: $table.severeAbdominalPain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fastBreathing => $composableBuilder(
    column: $table.fastBreathing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get feverWithWeakness => $composableBuilder(
    column: $table.feverWithWeakness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VisitsTable> {
  $$VisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get visitedAt =>
      $composableBuilder(column: $table.visitedAt, builder: (column) => column);

  GeneratedColumn<int> get systolicBpMmhg => $composableBuilder(
    column: $table.systolicBpMmhg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diastolicBpMmhg => $composableBuilder(
    column: $table.diastolicBpMmhg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pulseBpm =>
      $composableBuilder(column: $table.pulseBpm, builder: (column) => column);

  GeneratedColumn<double> get bloodSugarValue => $composableBuilder(
    column: $table.bloodSugarValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bloodSugarUnit => $composableBuilder(
    column: $table.bloodSugarUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bloodSugarMeasuredOn => $composableBuilder(
    column: $table.bloodSugarMeasuredOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bloodSugarSource => $composableBuilder(
    column: $table.bloodSugarSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get bloodSugarFasting => $composableBuilder(
    column: $table.bloodSugarFasting,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fetalMovement => $composableBuilder(
    column: $table.fetalMovement,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get swelling =>
      $composableBuilder(column: $table.swelling, builder: (column) => column);

  GeneratedColumn<bool> get bleeding =>
      $composableBuilder(column: $table.bleeding, builder: (column) => column);

  GeneratedColumn<bool> get fever =>
      $composableBuilder(column: $table.fever, builder: (column) => column);

  GeneratedColumn<String> get anaemiaSigns => $composableBuilder(
    column: $table.anaemiaSigns,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get urineSymptoms => $composableBuilder(
    column: $table.urineSymptoms,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get convulsions => $composableBuilder(
    column: $table.convulsions,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get severeHeadache => $composableBuilder(
    column: $table.severeHeadache,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get blurredVision => $composableBuilder(
    column: $table.blurredVision,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get severeAbdominalPain => $composableBuilder(
    column: $table.severeAbdominalPain,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get fastBreathing => $composableBuilder(
    column: $table.fastBreathing,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get feverWithWeakness => $composableBuilder(
    column: $table.feverWithWeakness,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );
}

class $$VisitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VisitsTable,
          LocalVisit,
          $$VisitsTableFilterComposer,
          $$VisitsTableOrderingComposer,
          $$VisitsTableAnnotationComposer,
          $$VisitsTableCreateCompanionBuilder,
          $$VisitsTableUpdateCompanionBuilder,
          (LocalVisit, BaseReferences<_$AppDatabase, $VisitsTable, LocalVisit>),
          LocalVisit,
          PrefetchHooks Function()
        > {
  $$VisitsTableTableManager(_$AppDatabase db, $VisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String> pregnancyId = const Value.absent(),
                Value<DateTime> visitedAt = const Value.absent(),
                Value<int?> systolicBpMmhg = const Value.absent(),
                Value<int?> diastolicBpMmhg = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<int?> pulseBpm = const Value.absent(),
                Value<double?> bloodSugarValue = const Value.absent(),
                Value<String?> bloodSugarUnit = const Value.absent(),
                Value<String?> bloodSugarMeasuredOn = const Value.absent(),
                Value<String?> bloodSugarSource = const Value.absent(),
                Value<bool?> bloodSugarFasting = const Value.absent(),
                Value<String?> fetalMovement = const Value.absent(),
                Value<bool> swelling = const Value.absent(),
                Value<bool> bleeding = const Value.absent(),
                Value<bool> fever = const Value.absent(),
                Value<String> anaemiaSigns = const Value.absent(),
                Value<bool> urineSymptoms = const Value.absent(),
                Value<bool?> convulsions = const Value.absent(),
                Value<bool?> severeHeadache = const Value.absent(),
                Value<bool?> blurredVision = const Value.absent(),
                Value<bool?> severeAbdominalPain = const Value.absent(),
                Value<bool?> fastBreathing = const Value.absent(),
                Value<bool?> feverWithWeakness = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitsCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                pregnancyId: pregnancyId,
                visitedAt: visitedAt,
                systolicBpMmhg: systolicBpMmhg,
                diastolicBpMmhg: diastolicBpMmhg,
                weightKg: weightKg,
                temperatureC: temperatureC,
                pulseBpm: pulseBpm,
                bloodSugarValue: bloodSugarValue,
                bloodSugarUnit: bloodSugarUnit,
                bloodSugarMeasuredOn: bloodSugarMeasuredOn,
                bloodSugarSource: bloodSugarSource,
                bloodSugarFasting: bloodSugarFasting,
                fetalMovement: fetalMovement,
                swelling: swelling,
                bleeding: bleeding,
                fever: fever,
                anaemiaSigns: anaemiaSigns,
                urineSymptoms: urineSymptoms,
                convulsions: convulsions,
                severeHeadache: severeHeadache,
                blurredVision: blurredVision,
                severeAbdominalPain: severeAbdominalPain,
                fastBreathing: fastBreathing,
                feverWithWeakness: feverWithWeakness,
                conflictId: conflictId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                required String pregnancyId,
                required DateTime visitedAt,
                Value<int?> systolicBpMmhg = const Value.absent(),
                Value<int?> diastolicBpMmhg = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<int?> pulseBpm = const Value.absent(),
                Value<double?> bloodSugarValue = const Value.absent(),
                Value<String?> bloodSugarUnit = const Value.absent(),
                Value<String?> bloodSugarMeasuredOn = const Value.absent(),
                Value<String?> bloodSugarSource = const Value.absent(),
                Value<bool?> bloodSugarFasting = const Value.absent(),
                Value<String?> fetalMovement = const Value.absent(),
                Value<bool> swelling = const Value.absent(),
                Value<bool> bleeding = const Value.absent(),
                Value<bool> fever = const Value.absent(),
                Value<String> anaemiaSigns = const Value.absent(),
                Value<bool> urineSymptoms = const Value.absent(),
                Value<bool?> convulsions = const Value.absent(),
                Value<bool?> severeHeadache = const Value.absent(),
                Value<bool?> blurredVision = const Value.absent(),
                Value<bool?> severeAbdominalPain = const Value.absent(),
                Value<bool?> fastBreathing = const Value.absent(),
                Value<bool?> feverWithWeakness = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitsCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                pregnancyId: pregnancyId,
                visitedAt: visitedAt,
                systolicBpMmhg: systolicBpMmhg,
                diastolicBpMmhg: diastolicBpMmhg,
                weightKg: weightKg,
                temperatureC: temperatureC,
                pulseBpm: pulseBpm,
                bloodSugarValue: bloodSugarValue,
                bloodSugarUnit: bloodSugarUnit,
                bloodSugarMeasuredOn: bloodSugarMeasuredOn,
                bloodSugarSource: bloodSugarSource,
                bloodSugarFasting: bloodSugarFasting,
                fetalMovement: fetalMovement,
                swelling: swelling,
                bleeding: bleeding,
                fever: fever,
                anaemiaSigns: anaemiaSigns,
                urineSymptoms: urineSymptoms,
                convulsions: convulsions,
                severeHeadache: severeHeadache,
                blurredVision: blurredVision,
                severeAbdominalPain: severeAbdominalPain,
                fastBreathing: fastBreathing,
                feverWithWeakness: feverWithWeakness,
                conflictId: conflictId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VisitsTable, LocalVisit>(table),
                  BaseReferences<_$AppDatabase, $VisitsTable, LocalVisit>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VisitsTable,
      LocalVisit,
      $$VisitsTableFilterComposer,
      $$VisitsTableOrderingComposer,
      $$VisitsTableAnnotationComposer,
      $$VisitsTableCreateCompanionBuilder,
      $$VisitsTableUpdateCompanionBuilder,
      (LocalVisit, BaseReferences<_$AppDatabase, $VisitsTable, LocalVisit>),
      LocalVisit,
      PrefetchHooks Function()
    >;
typedef $$RiskAssessmentsTableCreateCompanionBuilder =
    RiskAssessmentsCompanion Function({
      required String id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      required DateTime createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      required String visitId,
      required String pregnancyId,
      Value<String?> modelLevel,
      Value<String?> modelProbabilities,
      Value<String?> modelVersion,
      Value<String?> inputSet,
      required String ruleResult,
      required String triggeredRules,
      required String rulesVersion,
      required String finalLevel,
      required bool isEmergency,
      Value<String?> explanationKey,
      Value<int> rowid,
    });
typedef $$RiskAssessmentsTableUpdateCompanionBuilder =
    RiskAssessmentsCompanion Function({
      Value<String> id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      Value<DateTime> createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      Value<String> visitId,
      Value<String> pregnancyId,
      Value<String?> modelLevel,
      Value<String?> modelProbabilities,
      Value<String?> modelVersion,
      Value<String?> inputSet,
      Value<String> ruleResult,
      Value<String> triggeredRules,
      Value<String> rulesVersion,
      Value<String> finalLevel,
      Value<bool> isEmergency,
      Value<String?> explanationKey,
      Value<int> rowid,
    });

class $$RiskAssessmentsTableFilterComposer
    extends Composer<_$AppDatabase, $RiskAssessmentsTable> {
  $$RiskAssessmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelLevel => $composableBuilder(
    column: $table.modelLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelProbabilities => $composableBuilder(
    column: $table.modelProbabilities,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputSet => $composableBuilder(
    column: $table.inputSet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleResult => $composableBuilder(
    column: $table.ruleResult,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggeredRules => $composableBuilder(
    column: $table.triggeredRules,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalLevel => $composableBuilder(
    column: $table.finalLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEmergency => $composableBuilder(
    column: $table.isEmergency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationKey => $composableBuilder(
    column: $table.explanationKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RiskAssessmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $RiskAssessmentsTable> {
  $$RiskAssessmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelLevel => $composableBuilder(
    column: $table.modelLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelProbabilities => $composableBuilder(
    column: $table.modelProbabilities,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputSet => $composableBuilder(
    column: $table.inputSet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleResult => $composableBuilder(
    column: $table.ruleResult,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggeredRules => $composableBuilder(
    column: $table.triggeredRules,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalLevel => $composableBuilder(
    column: $table.finalLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEmergency => $composableBuilder(
    column: $table.isEmergency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationKey => $composableBuilder(
    column: $table.explanationKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RiskAssessmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RiskAssessmentsTable> {
  $$RiskAssessmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visitId =>
      $composableBuilder(column: $table.visitId, builder: (column) => column);

  GeneratedColumn<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelLevel => $composableBuilder(
    column: $table.modelLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelProbabilities => $composableBuilder(
    column: $table.modelProbabilities,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inputSet =>
      $composableBuilder(column: $table.inputSet, builder: (column) => column);

  GeneratedColumn<String> get ruleResult => $composableBuilder(
    column: $table.ruleResult,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triggeredRules => $composableBuilder(
    column: $table.triggeredRules,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get finalLevel => $composableBuilder(
    column: $table.finalLevel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEmergency => $composableBuilder(
    column: $table.isEmergency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationKey => $composableBuilder(
    column: $table.explanationKey,
    builder: (column) => column,
  );
}

class $$RiskAssessmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RiskAssessmentsTable,
          LocalRiskAssessment,
          $$RiskAssessmentsTableFilterComposer,
          $$RiskAssessmentsTableOrderingComposer,
          $$RiskAssessmentsTableAnnotationComposer,
          $$RiskAssessmentsTableCreateCompanionBuilder,
          $$RiskAssessmentsTableUpdateCompanionBuilder,
          (
            LocalRiskAssessment,
            BaseReferences<
              _$AppDatabase,
              $RiskAssessmentsTable,
              LocalRiskAssessment
            >,
          ),
          LocalRiskAssessment,
          PrefetchHooks Function()
        > {
  $$RiskAssessmentsTableTableManager(
    _$AppDatabase db,
    $RiskAssessmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RiskAssessmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RiskAssessmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RiskAssessmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String> visitId = const Value.absent(),
                Value<String> pregnancyId = const Value.absent(),
                Value<String?> modelLevel = const Value.absent(),
                Value<String?> modelProbabilities = const Value.absent(),
                Value<String?> modelVersion = const Value.absent(),
                Value<String?> inputSet = const Value.absent(),
                Value<String> ruleResult = const Value.absent(),
                Value<String> triggeredRules = const Value.absent(),
                Value<String> rulesVersion = const Value.absent(),
                Value<String> finalLevel = const Value.absent(),
                Value<bool> isEmergency = const Value.absent(),
                Value<String?> explanationKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RiskAssessmentsCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                visitId: visitId,
                pregnancyId: pregnancyId,
                modelLevel: modelLevel,
                modelProbabilities: modelProbabilities,
                modelVersion: modelVersion,
                inputSet: inputSet,
                ruleResult: ruleResult,
                triggeredRules: triggeredRules,
                rulesVersion: rulesVersion,
                finalLevel: finalLevel,
                isEmergency: isEmergency,
                explanationKey: explanationKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                required String visitId,
                required String pregnancyId,
                Value<String?> modelLevel = const Value.absent(),
                Value<String?> modelProbabilities = const Value.absent(),
                Value<String?> modelVersion = const Value.absent(),
                Value<String?> inputSet = const Value.absent(),
                required String ruleResult,
                required String triggeredRules,
                required String rulesVersion,
                required String finalLevel,
                required bool isEmergency,
                Value<String?> explanationKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RiskAssessmentsCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                visitId: visitId,
                pregnancyId: pregnancyId,
                modelLevel: modelLevel,
                modelProbabilities: modelProbabilities,
                modelVersion: modelVersion,
                inputSet: inputSet,
                ruleResult: ruleResult,
                triggeredRules: triggeredRules,
                rulesVersion: rulesVersion,
                finalLevel: finalLevel,
                isEmergency: isEmergency,
                explanationKey: explanationKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RiskAssessmentsTable, LocalRiskAssessment>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $RiskAssessmentsTable,
                    LocalRiskAssessment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RiskAssessmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RiskAssessmentsTable,
      LocalRiskAssessment,
      $$RiskAssessmentsTableFilterComposer,
      $$RiskAssessmentsTableOrderingComposer,
      $$RiskAssessmentsTableAnnotationComposer,
      $$RiskAssessmentsTableCreateCompanionBuilder,
      $$RiskAssessmentsTableUpdateCompanionBuilder,
      (
        LocalRiskAssessment,
        BaseReferences<
          _$AppDatabase,
          $RiskAssessmentsTable,
          LocalRiskAssessment
        >,
      ),
      LocalRiskAssessment,
      PrefetchHooks Function()
    >;
typedef $$RiskFlagsTableCreateCompanionBuilder = RiskFlagsCompanion Function({
  required String id,
  Value<int?> serverSeq,
  Value<String?> areaId,
  Value<String?> createdBy,
  required DateTime createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String?> conflictId,
  Value<String?> riskAssessmentId,
  Value<String?> visitId,
  Value<String?> healthDocumentId,
  required String pregnancyId,
  required String flagType,
  required String flagKey,
  required String rulesVersion,
  Value<int> rowid,
});
typedef $$RiskFlagsTableUpdateCompanionBuilder = RiskFlagsCompanion Function({
  Value<String> id,
  Value<int?> serverSeq,
  Value<String?> areaId,
  Value<String?> createdBy,
  Value<DateTime> createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String?> conflictId,
  Value<String?> riskAssessmentId,
  Value<String?> visitId,
  Value<String?> healthDocumentId,
  Value<String> pregnancyId,
  Value<String> flagType,
  Value<String> flagKey,
  Value<String> rulesVersion,
  Value<int> rowid,
});

class $$RiskFlagsTableFilterComposer
    extends Composer<_$AppDatabase, $RiskFlagsTable> {
  $$RiskFlagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get healthDocumentId => $composableBuilder(
    column: $table.healthDocumentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flagType => $composableBuilder(
    column: $table.flagType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flagKey => $composableBuilder(
    column: $table.flagKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RiskFlagsTableOrderingComposer
    extends Composer<_$AppDatabase, $RiskFlagsTable> {
  $$RiskFlagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get healthDocumentId => $composableBuilder(
    column: $table.healthDocumentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flagType => $composableBuilder(
    column: $table.flagType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flagKey => $composableBuilder(
    column: $table.flagKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RiskFlagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RiskFlagsTable> {
  $$RiskFlagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visitId =>
      $composableBuilder(column: $table.visitId, builder: (column) => column);

  GeneratedColumn<String> get healthDocumentId => $composableBuilder(
    column: $table.healthDocumentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flagType =>
      $composableBuilder(column: $table.flagType, builder: (column) => column);

  GeneratedColumn<String> get flagKey =>
      $composableBuilder(column: $table.flagKey, builder: (column) => column);

  GeneratedColumn<String> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => column,
  );
}

class $$RiskFlagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RiskFlagsTable,
          LocalRiskFlag,
          $$RiskFlagsTableFilterComposer,
          $$RiskFlagsTableOrderingComposer,
          $$RiskFlagsTableAnnotationComposer,
          $$RiskFlagsTableCreateCompanionBuilder,
          $$RiskFlagsTableUpdateCompanionBuilder,
          (
            LocalRiskFlag,
            BaseReferences<_$AppDatabase, $RiskFlagsTable, LocalRiskFlag>,
          ),
          LocalRiskFlag,
          PrefetchHooks Function()
        > {
  $$RiskFlagsTableTableManager(_$AppDatabase db, $RiskFlagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RiskFlagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RiskFlagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RiskFlagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String?> riskAssessmentId = const Value.absent(),
                Value<String?> visitId = const Value.absent(),
                Value<String?> healthDocumentId = const Value.absent(),
                Value<String> pregnancyId = const Value.absent(),
                Value<String> flagType = const Value.absent(),
                Value<String> flagKey = const Value.absent(),
                Value<String> rulesVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RiskFlagsCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                riskAssessmentId: riskAssessmentId,
                visitId: visitId,
                healthDocumentId: healthDocumentId,
                pregnancyId: pregnancyId,
                flagType: flagType,
                flagKey: flagKey,
                rulesVersion: rulesVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String?> riskAssessmentId = const Value.absent(),
                Value<String?> visitId = const Value.absent(),
                Value<String?> healthDocumentId = const Value.absent(),
                required String pregnancyId,
                required String flagType,
                required String flagKey,
                required String rulesVersion,
                Value<int> rowid = const Value.absent(),
              }) => RiskFlagsCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                riskAssessmentId: riskAssessmentId,
                visitId: visitId,
                healthDocumentId: healthDocumentId,
                pregnancyId: pregnancyId,
                flagType: flagType,
                flagKey: flagKey,
                rulesVersion: rulesVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RiskFlagsTable, LocalRiskFlag>(table),
                  BaseReferences<_$AppDatabase, $RiskFlagsTable, LocalRiskFlag>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RiskFlagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RiskFlagsTable,
      LocalRiskFlag,
      $$RiskFlagsTableFilterComposer,
      $$RiskFlagsTableOrderingComposer,
      $$RiskFlagsTableAnnotationComposer,
      $$RiskFlagsTableCreateCompanionBuilder,
      $$RiskFlagsTableUpdateCompanionBuilder,
      (
        LocalRiskFlag,
        BaseReferences<_$AppDatabase, $RiskFlagsTable, LocalRiskFlag>,
      ),
      LocalRiskFlag,
      PrefetchHooks Function()
    >;
typedef $$ReferralsTableCreateCompanionBuilder = ReferralsCompanion Function({
  required String id,
  Value<int?> serverSeq,
  Value<String?> areaId,
  Value<String?> createdBy,
  required DateTime createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String?> conflictId,
  required String pregnancyId,
  required String visitId,
  required String riskAssessmentId,
  Value<String?> hospitalId,
  required String riskFactors,
  required DateTime referredAt,
  Value<String?> followUpDueOn,
  Value<bool?> attended,
  Value<String?> outcome,
  Value<String?> outcomeNote,
  Value<DateTime?> outcomeRecordedAt,
  Value<int> rowid,
});
typedef $$ReferralsTableUpdateCompanionBuilder = ReferralsCompanion Function({
  Value<String> id,
  Value<int?> serverSeq,
  Value<String?> areaId,
  Value<String?> createdBy,
  Value<DateTime> createdOnDevice,
  Value<DateTime?> deletedAt,
  Value<int?> version,
  Value<String?> conflictId,
  Value<String> pregnancyId,
  Value<String> visitId,
  Value<String> riskAssessmentId,
  Value<String?> hospitalId,
  Value<String> riskFactors,
  Value<DateTime> referredAt,
  Value<String?> followUpDueOn,
  Value<bool?> attended,
  Value<String?> outcome,
  Value<String?> outcomeNote,
  Value<DateTime?> outcomeRecordedAt,
  Value<int> rowid,
});

class $$ReferralsTableFilterComposer
    extends Composer<_$AppDatabase, $ReferralsTable> {
  $$ReferralsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hospitalId => $composableBuilder(
    column: $table.hospitalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get riskFactors => $composableBuilder(
    column: $table.riskFactors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get referredAt => $composableBuilder(
    column: $table.referredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get followUpDueOn => $composableBuilder(
    column: $table.followUpDueOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get attended => $composableBuilder(
    column: $table.attended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcomeNote => $composableBuilder(
    column: $table.outcomeNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get outcomeRecordedAt => $composableBuilder(
    column: $table.outcomeRecordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReferralsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReferralsTable> {
  $$ReferralsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hospitalId => $composableBuilder(
    column: $table.hospitalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get riskFactors => $composableBuilder(
    column: $table.riskFactors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get referredAt => $composableBuilder(
    column: $table.referredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get followUpDueOn => $composableBuilder(
    column: $table.followUpDueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get attended => $composableBuilder(
    column: $table.attended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcomeNote => $composableBuilder(
    column: $table.outcomeNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get outcomeRecordedAt => $composableBuilder(
    column: $table.outcomeRecordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReferralsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReferralsTable> {
  $$ReferralsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visitId =>
      $composableBuilder(column: $table.visitId, builder: (column) => column);

  GeneratedColumn<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hospitalId => $composableBuilder(
    column: $table.hospitalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get riskFactors => $composableBuilder(
    column: $table.riskFactors,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get referredAt => $composableBuilder(
    column: $table.referredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get followUpDueOn => $composableBuilder(
    column: $table.followUpDueOn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get attended =>
      $composableBuilder(column: $table.attended, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get outcomeNote => $composableBuilder(
    column: $table.outcomeNote,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get outcomeRecordedAt => $composableBuilder(
    column: $table.outcomeRecordedAt,
    builder: (column) => column,
  );
}

class $$ReferralsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReferralsTable,
          LocalReferral,
          $$ReferralsTableFilterComposer,
          $$ReferralsTableOrderingComposer,
          $$ReferralsTableAnnotationComposer,
          $$ReferralsTableCreateCompanionBuilder,
          $$ReferralsTableUpdateCompanionBuilder,
          (
            LocalReferral,
            BaseReferences<_$AppDatabase, $ReferralsTable, LocalReferral>,
          ),
          LocalReferral,
          PrefetchHooks Function()
        > {
  $$ReferralsTableTableManager(_$AppDatabase db, $ReferralsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReferralsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReferralsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReferralsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String> pregnancyId = const Value.absent(),
                Value<String> visitId = const Value.absent(),
                Value<String> riskAssessmentId = const Value.absent(),
                Value<String?> hospitalId = const Value.absent(),
                Value<String> riskFactors = const Value.absent(),
                Value<DateTime> referredAt = const Value.absent(),
                Value<String?> followUpDueOn = const Value.absent(),
                Value<bool?> attended = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<String?> outcomeNote = const Value.absent(),
                Value<DateTime?> outcomeRecordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferralsCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                pregnancyId: pregnancyId,
                visitId: visitId,
                riskAssessmentId: riskAssessmentId,
                hospitalId: hospitalId,
                riskFactors: riskFactors,
                referredAt: referredAt,
                followUpDueOn: followUpDueOn,
                attended: attended,
                outcome: outcome,
                outcomeNote: outcomeNote,
                outcomeRecordedAt: outcomeRecordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                required String pregnancyId,
                required String visitId,
                required String riskAssessmentId,
                Value<String?> hospitalId = const Value.absent(),
                required String riskFactors,
                required DateTime referredAt,
                Value<String?> followUpDueOn = const Value.absent(),
                Value<bool?> attended = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<String?> outcomeNote = const Value.absent(),
                Value<DateTime?> outcomeRecordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferralsCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                pregnancyId: pregnancyId,
                visitId: visitId,
                riskAssessmentId: riskAssessmentId,
                hospitalId: hospitalId,
                riskFactors: riskFactors,
                referredAt: referredAt,
                followUpDueOn: followUpDueOn,
                attended: attended,
                outcome: outcome,
                outcomeNote: outcomeNote,
                outcomeRecordedAt: outcomeRecordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReferralsTable, LocalReferral>(table),
                  BaseReferences<_$AppDatabase, $ReferralsTable, LocalReferral>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReferralsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReferralsTable,
      LocalReferral,
      $$ReferralsTableFilterComposer,
      $$ReferralsTableOrderingComposer,
      $$ReferralsTableAnnotationComposer,
      $$ReferralsTableCreateCompanionBuilder,
      $$ReferralsTableUpdateCompanionBuilder,
      (
        LocalReferral,
        BaseReferences<_$AppDatabase, $ReferralsTable, LocalReferral>,
      ),
      LocalReferral,
      PrefetchHooks Function()
    >;
typedef $$EmergencyAlertsTableCreateCompanionBuilder =
    EmergencyAlertsCompanion Function({
      required String id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      required DateTime createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      required String pregnancyId,
      required String visitId,
      required String riskAssessmentId,
      required DateTime visitRecordedAt,
      required DateTime raisedAt,
      Value<int?> escalationSeconds,
      Value<DateTime?> escalationPromptedAt,
      Value<DateTime?> closedAt,
      Value<String?> closeReason,
      Value<DateTime?> receivedAt,
      Value<DateTime?> statusCheckedAt,
      Value<bool> valuesConfirmed,
      Value<int> rowid,
    });
typedef $$EmergencyAlertsTableUpdateCompanionBuilder =
    EmergencyAlertsCompanion Function({
      Value<String> id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      Value<DateTime> createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      Value<String> pregnancyId,
      Value<String> visitId,
      Value<String> riskAssessmentId,
      Value<DateTime> visitRecordedAt,
      Value<DateTime> raisedAt,
      Value<int?> escalationSeconds,
      Value<DateTime?> escalationPromptedAt,
      Value<DateTime?> closedAt,
      Value<String?> closeReason,
      Value<DateTime?> receivedAt,
      Value<DateTime?> statusCheckedAt,
      Value<bool> valuesConfirmed,
      Value<int> rowid,
    });

class $$EmergencyAlertsTableFilterComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get visitRecordedAt => $composableBuilder(
    column: $table.visitRecordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get raisedAt => $composableBuilder(
    column: $table.raisedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get escalationSeconds => $composableBuilder(
    column: $table.escalationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get escalationPromptedAt => $composableBuilder(
    column: $table.escalationPromptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closeReason => $composableBuilder(
    column: $table.closeReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get statusCheckedAt => $composableBuilder(
    column: $table.statusCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get valuesConfirmed => $composableBuilder(
    column: $table.valuesConfirmed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EmergencyAlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get visitRecordedAt => $composableBuilder(
    column: $table.visitRecordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get raisedAt => $composableBuilder(
    column: $table.raisedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get escalationSeconds => $composableBuilder(
    column: $table.escalationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get escalationPromptedAt => $composableBuilder(
    column: $table.escalationPromptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closeReason => $composableBuilder(
    column: $table.closeReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get statusCheckedAt => $composableBuilder(
    column: $table.statusCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get valuesConfirmed => $composableBuilder(
    column: $table.valuesConfirmed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EmergencyAlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pregnancyId => $composableBuilder(
    column: $table.pregnancyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visitId =>
      $composableBuilder(column: $table.visitId, builder: (column) => column);

  GeneratedColumn<String> get riskAssessmentId => $composableBuilder(
    column: $table.riskAssessmentId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get visitRecordedAt => $composableBuilder(
    column: $table.visitRecordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get raisedAt =>
      $composableBuilder(column: $table.raisedAt, builder: (column) => column);

  GeneratedColumn<int> get escalationSeconds => $composableBuilder(
    column: $table.escalationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get escalationPromptedAt => $composableBuilder(
    column: $table.escalationPromptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<String> get closeReason => $composableBuilder(
    column: $table.closeReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get statusCheckedAt => $composableBuilder(
    column: $table.statusCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get valuesConfirmed => $composableBuilder(
    column: $table.valuesConfirmed,
    builder: (column) => column,
  );
}

class $$EmergencyAlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmergencyAlertsTable,
          LocalEmergencyAlert,
          $$EmergencyAlertsTableFilterComposer,
          $$EmergencyAlertsTableOrderingComposer,
          $$EmergencyAlertsTableAnnotationComposer,
          $$EmergencyAlertsTableCreateCompanionBuilder,
          $$EmergencyAlertsTableUpdateCompanionBuilder,
          (
            LocalEmergencyAlert,
            BaseReferences<
              _$AppDatabase,
              $EmergencyAlertsTable,
              LocalEmergencyAlert
            >,
          ),
          LocalEmergencyAlert,
          PrefetchHooks Function()
        > {
  $$EmergencyAlertsTableTableManager(
    _$AppDatabase db,
    $EmergencyAlertsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmergencyAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmergencyAlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmergencyAlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String> pregnancyId = const Value.absent(),
                Value<String> visitId = const Value.absent(),
                Value<String> riskAssessmentId = const Value.absent(),
                Value<DateTime> visitRecordedAt = const Value.absent(),
                Value<DateTime> raisedAt = const Value.absent(),
                Value<int?> escalationSeconds = const Value.absent(),
                Value<DateTime?> escalationPromptedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String?> closeReason = const Value.absent(),
                Value<DateTime?> receivedAt = const Value.absent(),
                Value<DateTime?> statusCheckedAt = const Value.absent(),
                Value<bool> valuesConfirmed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmergencyAlertsCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                pregnancyId: pregnancyId,
                visitId: visitId,
                riskAssessmentId: riskAssessmentId,
                visitRecordedAt: visitRecordedAt,
                raisedAt: raisedAt,
                escalationSeconds: escalationSeconds,
                escalationPromptedAt: escalationPromptedAt,
                closedAt: closedAt,
                closeReason: closeReason,
                receivedAt: receivedAt,
                statusCheckedAt: statusCheckedAt,
                valuesConfirmed: valuesConfirmed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                required String pregnancyId,
                required String visitId,
                required String riskAssessmentId,
                required DateTime visitRecordedAt,
                required DateTime raisedAt,
                Value<int?> escalationSeconds = const Value.absent(),
                Value<DateTime?> escalationPromptedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String?> closeReason = const Value.absent(),
                Value<DateTime?> receivedAt = const Value.absent(),
                Value<DateTime?> statusCheckedAt = const Value.absent(),
                Value<bool> valuesConfirmed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmergencyAlertsCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                pregnancyId: pregnancyId,
                visitId: visitId,
                riskAssessmentId: riskAssessmentId,
                visitRecordedAt: visitRecordedAt,
                raisedAt: raisedAt,
                escalationSeconds: escalationSeconds,
                escalationPromptedAt: escalationPromptedAt,
                closedAt: closedAt,
                closeReason: closeReason,
                receivedAt: receivedAt,
                statusCheckedAt: statusCheckedAt,
                valuesConfirmed: valuesConfirmed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmergencyAlertsTable, LocalEmergencyAlert>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $EmergencyAlertsTable,
                    LocalEmergencyAlert
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EmergencyAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmergencyAlertsTable,
      LocalEmergencyAlert,
      $$EmergencyAlertsTableFilterComposer,
      $$EmergencyAlertsTableOrderingComposer,
      $$EmergencyAlertsTableAnnotationComposer,
      $$EmergencyAlertsTableCreateCompanionBuilder,
      $$EmergencyAlertsTableUpdateCompanionBuilder,
      (
        LocalEmergencyAlert,
        BaseReferences<
          _$AppDatabase,
          $EmergencyAlertsTable,
          LocalEmergencyAlert
        >,
      ),
      LocalEmergencyAlert,
      PrefetchHooks Function()
    >;
typedef $$AlertAttemptsTableCreateCompanionBuilder =
    AlertAttemptsCompanion Function({
      required String id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      required DateTime createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      required String alertId,
      required String channel,
      required String recipient,
      required String status,
      Value<String?> confirmation,
      required DateTime attemptedAt,
      Value<int> rowid,
    });
typedef $$AlertAttemptsTableUpdateCompanionBuilder =
    AlertAttemptsCompanion Function({
      Value<String> id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      Value<DateTime> createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      Value<String> alertId,
      Value<String> channel,
      Value<String> recipient,
      Value<String> status,
      Value<String?> confirmation,
      Value<DateTime> attemptedAt,
      Value<int> rowid,
    });

class $$AlertAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertAttemptsTable> {
  $$AlertAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertId => $composableBuilder(
    column: $table.alertId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipient => $composableBuilder(
    column: $table.recipient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confirmation => $composableBuilder(
    column: $table.confirmation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlertAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertAttemptsTable> {
  $$AlertAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertId => $composableBuilder(
    column: $table.alertId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipient => $composableBuilder(
    column: $table.recipient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confirmation => $composableBuilder(
    column: $table.confirmation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlertAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertAttemptsTable> {
  $$AlertAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alertId =>
      $composableBuilder(column: $table.alertId, builder: (column) => column);

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get recipient =>
      $composableBuilder(column: $table.recipient, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get confirmation => $composableBuilder(
    column: $table.confirmation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => column,
  );
}

class $$AlertAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertAttemptsTable,
          LocalAlertAttempt,
          $$AlertAttemptsTableFilterComposer,
          $$AlertAttemptsTableOrderingComposer,
          $$AlertAttemptsTableAnnotationComposer,
          $$AlertAttemptsTableCreateCompanionBuilder,
          $$AlertAttemptsTableUpdateCompanionBuilder,
          (
            LocalAlertAttempt,
            BaseReferences<
              _$AppDatabase,
              $AlertAttemptsTable,
              LocalAlertAttempt
            >,
          ),
          LocalAlertAttempt,
          PrefetchHooks Function()
        > {
  $$AlertAttemptsTableTableManager(_$AppDatabase db, $AlertAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String> alertId = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<String> recipient = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> confirmation = const Value.absent(),
                Value<DateTime> attemptedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlertAttemptsCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                alertId: alertId,
                channel: channel,
                recipient: recipient,
                status: status,
                confirmation: confirmation,
                attemptedAt: attemptedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                required String alertId,
                required String channel,
                required String recipient,
                required String status,
                Value<String?> confirmation = const Value.absent(),
                required DateTime attemptedAt,
                Value<int> rowid = const Value.absent(),
              }) => AlertAttemptsCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                alertId: alertId,
                channel: channel,
                recipient: recipient,
                status: status,
                confirmation: confirmation,
                attemptedAt: attemptedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertAttemptsTable, LocalAlertAttempt>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AlertAttemptsTable,
                    LocalAlertAttempt
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlertAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertAttemptsTable,
      LocalAlertAttempt,
      $$AlertAttemptsTableFilterComposer,
      $$AlertAttemptsTableOrderingComposer,
      $$AlertAttemptsTableAnnotationComposer,
      $$AlertAttemptsTableCreateCompanionBuilder,
      $$AlertAttemptsTableUpdateCompanionBuilder,
      (
        LocalAlertAttempt,
        BaseReferences<_$AppDatabase, $AlertAttemptsTable, LocalAlertAttempt>,
      ),
      LocalAlertAttempt,
      PrefetchHooks Function()
    >;
typedef $$AlertAcknowledgementsTableCreateCompanionBuilder =
    AlertAcknowledgementsCompanion Function({
      required String id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      required DateTime createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      required String alertId,
      required String method,
      required DateTime acknowledgedAt,
      Value<int> rowid,
    });
typedef $$AlertAcknowledgementsTableUpdateCompanionBuilder =
    AlertAcknowledgementsCompanion Function({
      Value<String> id,
      Value<int?> serverSeq,
      Value<String?> areaId,
      Value<String?> createdBy,
      Value<DateTime> createdOnDevice,
      Value<DateTime?> deletedAt,
      Value<int?> version,
      Value<String?> conflictId,
      Value<String> alertId,
      Value<String> method,
      Value<DateTime> acknowledgedAt,
      Value<int> rowid,
    });

class $$AlertAcknowledgementsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertAcknowledgementsTable> {
  $$AlertAcknowledgementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertId => $composableBuilder(
    column: $table.alertId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlertAcknowledgementsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertAcknowledgementsTable> {
  $$AlertAcknowledgementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertId => $composableBuilder(
    column: $table.alertId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlertAcknowledgementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertAcknowledgementsTable> {
  $$AlertAcknowledgementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdOnDevice => $composableBuilder(
    column: $table.createdOnDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get conflictId => $composableBuilder(
    column: $table.conflictId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alertId =>
      $composableBuilder(column: $table.alertId, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => column,
  );
}

class $$AlertAcknowledgementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertAcknowledgementsTable,
          LocalAlertAcknowledgement,
          $$AlertAcknowledgementsTableFilterComposer,
          $$AlertAcknowledgementsTableOrderingComposer,
          $$AlertAcknowledgementsTableAnnotationComposer,
          $$AlertAcknowledgementsTableCreateCompanionBuilder,
          $$AlertAcknowledgementsTableUpdateCompanionBuilder,
          (
            LocalAlertAcknowledgement,
            BaseReferences<
              _$AppDatabase,
              $AlertAcknowledgementsTable,
              LocalAlertAcknowledgement
            >,
          ),
          LocalAlertAcknowledgement,
          PrefetchHooks Function()
        > {
  $$AlertAcknowledgementsTableTableManager(
    _$AppDatabase db,
    $AlertAcknowledgementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertAcknowledgementsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AlertAcknowledgementsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AlertAcknowledgementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> createdOnDevice = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                Value<String> alertId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<DateTime> acknowledgedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlertAcknowledgementsCompanion(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                alertId: alertId,
                method: method,
                acknowledgedAt: acknowledgedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> serverSeq = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime createdOnDevice,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<String?> conflictId = const Value.absent(),
                required String alertId,
                required String method,
                required DateTime acknowledgedAt,
                Value<int> rowid = const Value.absent(),
              }) => AlertAcknowledgementsCompanion.insert(
                id: id,
                serverSeq: serverSeq,
                areaId: areaId,
                createdBy: createdBy,
                createdOnDevice: createdOnDevice,
                deletedAt: deletedAt,
                version: version,
                conflictId: conflictId,
                alertId: alertId,
                method: method,
                acknowledgedAt: acknowledgedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AlertAcknowledgementsTable,
                    LocalAlertAcknowledgement
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AlertAcknowledgementsTable,
                    LocalAlertAcknowledgement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlertAcknowledgementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertAcknowledgementsTable,
      LocalAlertAcknowledgement,
      $$AlertAcknowledgementsTableFilterComposer,
      $$AlertAcknowledgementsTableOrderingComposer,
      $$AlertAcknowledgementsTableAnnotationComposer,
      $$AlertAcknowledgementsTableCreateCompanionBuilder,
      $$AlertAcknowledgementsTableUpdateCompanionBuilder,
      (
        LocalAlertAcknowledgement,
        BaseReferences<
          _$AppDatabase,
          $AlertAcknowledgementsTable,
          LocalAlertAcknowledgement
        >,
      ),
      LocalAlertAcknowledgement,
      PrefetchHooks Function()
    >;
typedef $$ReportImagesTableCreateCompanionBuilder =
    ReportImagesCompanion Function({
      required String documentId,
      required Uint8List jpeg,
      Value<bool> uploaded,
      Value<int> rowid,
    });
typedef $$ReportImagesTableUpdateCompanionBuilder =
    ReportImagesCompanion Function({
      Value<String> documentId,
      Value<Uint8List> jpeg,
      Value<bool> uploaded,
      Value<int> rowid,
    });

class $$ReportImagesTableFilterComposer
    extends Composer<_$AppDatabase, $ReportImagesTable> {
  $$ReportImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get jpeg => $composableBuilder(
    column: $table.jpeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReportImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReportImagesTable> {
  $$ReportImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get jpeg => $composableBuilder(
    column: $table.jpeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReportImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReportImagesTable> {
  $$ReportImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get jpeg =>
      $composableBuilder(column: $table.jpeg, builder: (column) => column);

  GeneratedColumn<bool> get uploaded =>
      $composableBuilder(column: $table.uploaded, builder: (column) => column);
}

class $$ReportImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReportImagesTable,
          ReportImage,
          $$ReportImagesTableFilterComposer,
          $$ReportImagesTableOrderingComposer,
          $$ReportImagesTableAnnotationComposer,
          $$ReportImagesTableCreateCompanionBuilder,
          $$ReportImagesTableUpdateCompanionBuilder,
          (
            ReportImage,
            BaseReferences<_$AppDatabase, $ReportImagesTable, ReportImage>,
          ),
          ReportImage,
          PrefetchHooks Function()
        > {
  $$ReportImagesTableTableManager(_$AppDatabase db, $ReportImagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReportImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReportImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReportImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> documentId = const Value.absent(),
                Value<Uint8List> jpeg = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportImagesCompanion(
                documentId: documentId,
                jpeg: jpeg,
                uploaded: uploaded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String documentId,
                required Uint8List jpeg,
                Value<bool> uploaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportImagesCompanion.insert(
                documentId: documentId,
                jpeg: jpeg,
                uploaded: uploaded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReportImagesTable, ReportImage>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReportImagesTable,
                    ReportImage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReportImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReportImagesTable,
      ReportImage,
      $$ReportImagesTableFilterComposer,
      $$ReportImagesTableOrderingComposer,
      $$ReportImagesTableAnnotationComposer,
      $$ReportImagesTableCreateCompanionBuilder,
      $$ReportImagesTableUpdateCompanionBuilder,
      (
        ReportImage,
        BaseReferences<_$AppDatabase, $ReportImagesTable, ReportImage>,
      ),
      ReportImage,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required String entityTable,
  required String recordId,
  required String payload,
  Value<int> priority,
  Value<int> attempts,
  Value<String?> lastError,
  required DateTime queuedAt,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<String> entityTable,
  Value<String> recordId,
  Value<String> payload,
  Value<int> priority,
  Value<int> attempts,
  Value<String?> lastError,
  Value<DateTime> queuedAt,
});

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxEntry,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entityTable = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                entityTable: entityTable,
                recordId: recordId,
                payload: payload,
                priority: priority,
                attempts: attempts,
                lastError: lastError,
                queuedAt: queuedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entityTable,
                required String recordId,
                required String payload,
                Value<int> priority = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime queuedAt,
              }) => OutboxCompanion.insert(
                id: id,
                entityTable: entityTable,
                recordId: recordId,
                payload: payload,
                priority: priority,
                attempts: attempts,
                lastError: lastError,
                queuedAt: queuedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxEntry>(table),
                  BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxEntry,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxEntry, BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateData,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateData,
            BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateData>,
          ),
          SyncStateData,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTable, SyncStateData>(table),
                  BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateData,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (
        SyncStateData,
        BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateData>,
      ),
      SyncStateData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HouseholdsTableTableManager get households =>
      $$HouseholdsTableTableManager(_db, _db.households);
  $$WomenTableTableManager get women =>
      $$WomenTableTableManager(_db, _db.women);
  $$PregnanciesTableTableManager get pregnancies =>
      $$PregnanciesTableTableManager(_db, _db.pregnancies);
  $$ObstetricHistoryTableTableManager get obstetricHistory =>
      $$ObstetricHistoryTableTableManager(_db, _db.obstetricHistory);
  $$VisitsTableTableManager get visits =>
      $$VisitsTableTableManager(_db, _db.visits);
  $$RiskAssessmentsTableTableManager get riskAssessments =>
      $$RiskAssessmentsTableTableManager(_db, _db.riskAssessments);
  $$RiskFlagsTableTableManager get riskFlags =>
      $$RiskFlagsTableTableManager(_db, _db.riskFlags);
  $$ReferralsTableTableManager get referrals =>
      $$ReferralsTableTableManager(_db, _db.referrals);
  $$EmergencyAlertsTableTableManager get emergencyAlerts =>
      $$EmergencyAlertsTableTableManager(_db, _db.emergencyAlerts);
  $$AlertAttemptsTableTableManager get alertAttempts =>
      $$AlertAttemptsTableTableManager(_db, _db.alertAttempts);
  $$AlertAcknowledgementsTableTableManager get alertAcknowledgements =>
      $$AlertAcknowledgementsTableTableManager(_db, _db.alertAcknowledgements);
  $$ReportImagesTableTableManager get reportImages =>
      $$ReportImagesTableTableManager(_db, _db.reportImages);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
}
