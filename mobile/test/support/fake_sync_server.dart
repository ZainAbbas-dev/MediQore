import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mediqore/auth/pin_reset.dart';

/// JSON response encoded as UTF-8, like the real API (Urdu text included).
http.Response _json(Object body, int status) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json; charset=utf-8'});

http.Response _error(int status, String code) => _json({
  'error': {'code': code, 'message': code},
}, status);

/// A fake API for tests: activation with the admin's one-time code and its
/// activation secret (M1 FE-2), sign-in again on an activated phone, rotating
/// refresh tokens, and /sync that keeps records in memory and numbers them like
/// the real server (one global sequence).
class FakeSyncServer {
  FakeSyncServer({this.username = 'lhw.demo', this.password = 'demo-password', this.userId = 'user-1'});

  String username;
  String password;
  String userId;
  String fullName = 'Demo LHW';
  String? fullNameUr;
  String? lhwCode = 'LHW-DEMO-001';
  String areaId = 'area-1';
  String areaName = 'Demo Area 1';

  /// Only LHW accounts may use the app (APP_FOR_LHWS otherwise).
  String role = 'lhw';

  /// Sent at sign-in: the highest patient number used with this LHW code (M2 FE-1).
  int lastPatientNumber = 0;

  /// The phone's activation number, sent with every session (M2 FE-1); null
  /// plays a server from before it existed.
  int? activationNumber = 3;
  bool deactivated = false;
  bool offline = false;
  Future<void> Function()? afterPush;
  Future<void> Function()? beforePull;
  bool rejectNextPushEnvelope = false;
  final Map<(String, String), Map<String, dynamic>> _receipts = {};

  /// Phones activated for the account.
  final Set<String> activatedDevices = {};

  /// The unused activation code the admin issued, if any.
  String? activationCode;

  /// The secret activation sends to the phone (32 bytes of 7, base64url), the
  /// same as the API's shared test vector.
  static final List<int> activationSecret = List.filled(32, 7);

  /// The area supervisors sent with every session, for the emergency call.
  List<Map<String, String>> supervisors = [
    {'name': 'Syn Supervisor', 'phone': '0000-1112223'},
  ];
  final Set<String> revokedRefreshTokens = {};
  final Set<String> validAccessTokens = {};
  final Set<String> validRefreshTokens = {};
  final List<String> requests = [];

  /// The full address of each request, to check which server the app called.
  final List<Uri> urls = [];

  final Map<String, Map<String, dynamic>> records = {};
  final List<List<Map<String, dynamic>>> pushedBatches = [];
  final Set<String> rejectIds = {};

  /// Records the server holds on its Conflict Review page instead of applying
  /// them (M3 FE-2). An edit made on an older version than the server's is held
  /// too, as the real server does.
  final Set<String> holdIds = {};

  /// GET /sync/config answers (M3 FE-2); its hash changes when it changes.
  Map<String, dynamic> config = {
    'facilities': [
      {'id': 'facility-1', 'kind': 'hospital', 'name': 'Synthetic DHQ', 'type': 'DHQ', 'phone': '0000-1111111'},
    ],
    'escalationContact': null,
    'campaigns': <Object>[],
    'clinicalRules': null,
  };
  int configRequests = 0;

  /// The report images received, by document (M6 FE-2).
  final Map<String, List<int>> images = {};
  bool failImages = false;

  /// When each alert reached the Internet option, and who acknowledged it (M5).
  final Map<String, String> raised = {};
  final Map<String, Map<String, String>> acknowledgements = {};

  /// The supervisor presses Acknowledge on the portal.
  void acknowledge(String alertId, {String at = '2026-12-27T09:40:00.000Z'}) =>
      acknowledgements[alertId] = {'id': 'ack-$alertId', 'method': 'dashboard', 'acknowledgedAt': at};
  int _seq = 0;
  int _tokens = 0;

  /// Marks [deviceId] activated, as if it had been activated earlier.
  void activate(String deviceId) => activatedDevices.add(deviceId);

  /// Issues an activation code, as an admin would on the portal; an earlier
  /// unused code stops working.
  String issueActivationCode() => activationCode = 'K7QM-4R2X';

  /// The reply code the portal gives a supervisor for [challenge].
  String replyCodeFor(String challenge) => resetReplyFor(activationSecret, challenge);

  /// Makes every access token expire, so the next request gets 401.
  void expireAccessTokens() => validAccessTokens.clear();

  Map<String, dynamic> _session(String? deviceId) {
    final access = 'access-${++_tokens}';
    final refresh = 'refresh-$_tokens-0123456789abcdef';
    validAccessTokens.add(access);
    validRefreshTokens.add(refresh);
    return {
      'status': 'ok',
      'accessToken': access,
      'tokenType': 'Bearer',
      'expiresIn': '15m',
      'refreshToken': refresh,
      'refreshExpiresAt': '2026-11-01T00:00:00.000Z',
      'supervisors': supervisors,
      'activationNumber': activationNumber,
      'user': {
        'id': userId,
        'username': username,
        'role': 'lhw',
        'fullName': fullName,
        'fullNameUr': ?fullNameUr,
        'lhwCode': lhwCode,
        'areaId': areaId,
        'areaName': areaName,
        'lastPatientNumber': lastPatientNumber,
      },
    };
  }

  late final MockClient client = MockClient((request) async {
    if (offline) throw http.ClientException('no network');
    final path = request.url.path;
    requests.add('${request.method} ${path.replaceFirst('/api/v1', '')}');
    urls.add(request.url);
    final isJson = request.headers['content-type']?.startsWith('image/') != true;
    final body = !isJson || request.body.isEmpty ? <String, dynamic>{} : jsonDecode(request.body) as Map<String, dynamic>;

    if (path.endsWith('/auth/login') || path.endsWith('/auth/activate')) {
      if ((body['username'] as String).toLowerCase() != username.toLowerCase() || body['password'] != password) {
        return _error(401, 'INVALID_CREDENTIALS');
      }
      if (deactivated) return _error(403, 'ACCOUNT_INACTIVE');
      if (role != 'lhw') return _error(403, 'APP_FOR_LHWS');
      final deviceId = body['deviceId'] as String?;
      if (deviceId == null) return _error(400, 'DEVICE_REQUIRED');
      if (path.endsWith('/auth/activate')) {
        final typed = (body['activationCode'] as String).toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
        final issued = activationCode?.replaceAll('-', '');
        if (issued == null || typed != issued) return _error(400, 'ACTIVATION_CODE_INVALID');
        activationCode = null;
        activatedDevices.add(deviceId);
        return _json({..._session(deviceId), 'activationSecret': base64Url.encode(activationSecret).replaceAll('=', '')}, 200);
      }
      if (!activatedDevices.contains(deviceId)) return _error(403, 'ACTIVATION_REQUIRED');
      return _json(_session(deviceId), 200);
    }
    if (path.endsWith('/auth/refresh')) {
      final token = body['refreshToken'] as String;
      if (!validRefreshTokens.remove(token)) return _error(401, 'INVALID_REFRESH_TOKEN');
      if (deactivated) return _error(403, 'ACCOUNT_INACTIVE');
      return _json(_session(null), 200);
    }
    if (path.endsWith('/auth/logout')) {
      final token = body['refreshToken'] as String;
      validRefreshTokens.remove(token);
      revokedRefreshTokens.add(token);
      return http.Response('', 204);
    }

    final auth = request.headers['Authorization'] ?? '';
    if (!auth.startsWith('Bearer ') || !validAccessTokens.contains(auth.substring(7))) {
      return _error(401, 'UNAUTHORIZED');
    }
    if (deactivated) return _error(403, 'ACCOUNT_INACTIVE');

    if (path.endsWith('/sync/push')) {
      if (!activatedDevices.contains(body['deviceId'])) return _error(403, 'DEVICE_NOT_ALLOWED');
      final batch = (body['records'] as List).cast<Map<String, dynamic>>();
      pushedBatches.add(batch);
      if (rejectNextPushEnvelope) {
        rejectNextPushEnvelope = false;
        return _error(400, 'VALIDATION_ERROR');
      }
      final device = body['deviceId'] as String;
      final results = [for (final record in batch) _pushRecord(device, record)];
      final hook = afterPush;
      afterPush = null;
      if (hook != null) await hook();
      return _json({'results': results}, 200);
    }
    if (path.endsWith('/sync/pull')) {
      if (beforePull case final hook?) await hook();
      final since = int.parse(request.url.queryParameters['since']!);
      final limit = int.parse(request.url.queryParameters['limit']!);
      final newer = records.values.where((r) => r['areaId'] == areaId && (r['serverSeq'] as int) > since).toList()
        ..sort((a, b) => (a['serverSeq'] as int).compareTo(b['serverSeq'] as int));
      final page = newer.take(limit).map(Map.of).toList();
      return _json({
        'records': page,
        'nextSince': page.isEmpty ? since : page.last['serverSeq'],
        'hasMore': newer.length > limit,
      }, 200);
    }
    if (RegExp(r'/sync/documents/([^/]+)/image$').firstMatch(path) case final match?) {
      final id = match.group(1)!;
      if (failImages) return _error(503, 'UNAVAILABLE');
      if (records[id]?['table'] != 'health_documents') return _error(404, 'NOT_FOUND');
      images[id] = request.bodyBytes;
      return http.Response('', 204);
    }
    if (RegExp(r'/sync/pregnancies/([^/]+)/progress-report$').firstMatch(path) case final match?) {
      if (records[match.group(1)]?['table'] != 'pregnancies') return _error(404, 'NOT_FOUND');
      return http.Response.bytes(utf8.encode('%PDF-synthetic'), 200, headers: {'content-type': 'application/pdf'});
    }
    if (path.endsWith('/sync/config')) {
      configRequests++;
      final hash = 'c${jsonEncode(config).hashCode.toRadixString(16).padLeft(63, '0')}';
      if (request.url.queryParameters['have'] == hash) return _json({'configVersion': hash, 'unchanged': true}, 200);
      return _json({'configVersion': hash, 'unchanged': false, ...config}, 200);
    }
    if (RegExp(r'/alerts/([^/]+)/(raise|status)$').firstMatch(path) case final match?) {
      final id = match.group(1)!;
      if (records[id]?['table'] != 'emergency_alerts') return _error(404, 'NOT_FOUND');
      if (match.group(2) == 'raise') raised[id] ??= '2026-12-27T09:31:00.000Z';
      return _json({'alertId': id, 'receivedAt': raised[id], 'acknowledgement': acknowledgements[id]}, 200);
    }
    return http.Response('', 404);
  });

  Map<String, dynamic> _pushRecord(String device, Map<String, dynamic> record) {
    final operation = record['operationId'] as String?;
    final key = operation == null ? null : (device, operation);
    final receipt = _receipts[key];
    if (receipt != null) return receipt;
    final id = record['id'];
    final table = record['table'];
    if (rejectIds.contains(id)) {
      return {'table': table, 'id': id, 'status': 'rejected', 'reason': 'OUT_OF_AREA'};
    }
    final result = holdIds.contains(id) || _outdated(record)
        ? {'table': table, 'id': id, 'status': 'conflict', 'conflictId': 'conflict-$id'}
        : _store(record);
    if (key != null) _receipts[key] = result;
    return result;
  }

  // An edit made on an older version than the server's (M3 FE-2).
  bool _outdated(Map<String, dynamic> r) {
    final stored = records[r['id']];
    final base = r['baseVersion'] as int?;
    if (stored == null) return false;
    if (base != null) return base < (stored['version'] as int);
    return r['operationId'] != null && jsonEncode(r['data']) != jsonEncode(stored['data']);
  }

  Map<String, dynamic> _store(Map<String, dynamic> r) {
    final stored = records[r['id']];
    final status = stored != null ? 'updated' : 'created';
    final version = stored == null ? 1 : (stored['version'] as int) + 1;
    records[r['id'] as String] = {
      'table': r['table'],
      'id': r['id'],
      // The area the phone made the record in, as the real server keeps it (M1 FE-3).
      'areaId': r['areaId'] ?? areaId,
      'serverSeq': ++_seq,
      'version': version,
      'createdOnDevice': r['createdOnDevice'],
      'deleted': r['deleted'] ?? false,
      'data': r['data'],
    };
    return {'table': r['table'], 'id': r['id'], 'status': status, 'serverSeq': _seq, 'version': version};
  }

  /// Another phone's accepted edit of a stored record: its version rises.
  void editOnServer(String id, Map<String, dynamic> changes) {
    final stored = records[id]!;
    records[id] = {
      ...stored,
      'serverSeq': ++_seq,
      'version': (stored['version'] as int) + 1,
      'data': {...stored['data'] as Map<String, dynamic>, ...changes},
    };
  }

  /// A household created by another phone, in the current area unless [inArea] is given.
  void addFromAnotherDevice(String id, String village, {String? inArea}) => addRecord(
        'households',
        id,
        {'householdNumber': null, 'address': null, 'village': village, 'latitude': 33.7, 'longitude': 73.1},
        inArea: inArea,
      );

  /// Any record created by another phone; each call gets the next server number.
  /// A [deleted] record arrives at the next pull as deleted.
  void addRecord(String table, String id, Map<String, dynamic> data, {String? inArea, bool deleted = false}) {
    records[id] = {
      'table': table,
      'id': id,
      'areaId': inArea ?? areaId,
      'serverSeq': ++_seq,
      'version': ((records[id]?['version'] as int?) ?? 0) + 1,
      'createdOnDevice': '2026-10-01T08:00:00.000Z',
      'deleted': deleted,
      'data': data,
    };
  }

  /// A supervisor's decision on a held record (M3 FE-2): the record is stored,
  /// as deleted when it was a duplicate (keep_existing), and the phone gets it
  /// at its next pull.
  void resolveHeld(Map<String, dynamic> pushed, {required bool keep}) {
    holdIds.remove(pushed['id']);
    addRecord(pushed['table'] as String, pushed['id'] as String, pushed['data'] as Map<String, dynamic>, deleted: !keep);
  }
}
