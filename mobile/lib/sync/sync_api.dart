import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../auth/local_account.dart';

/// Base URL of the REST API, set at build time:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1
/// The default reaches a server on the development machine from the Android emulator.
const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000/api/v1');

/// An error answer from the API, in its standard `{ "error": { code, message } }` shape.
/// The server could not be reached: no connection, no answer in time, or a
/// failed secure connection. Records stay on the phone and sync later.
bool isNetworkError(Object error) =>
    error is SocketException || error is http.ClientException || error is TimeoutException || error is HandshakeException;

class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message);

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => 'ApiException($statusCode $code: $message)';
}

/// One record in a pull response.
class PulledRecord {
  PulledRecord({
    required this.table,
    required this.id,
    required this.serverSeq,
    required this.deleted,
    required this.data,
    this.areaId,
    this.createdOnDevice,
    this.version,
    this.pendingConflictIds = const [],
  });

  factory PulledRecord.fromJson(Map<String, dynamic> json) => PulledRecord(
        table: json['table'] as String,
        id: json['id'] as String,
        areaId: json['areaId'] as String?,
        serverSeq: json['serverSeq'] as int,
        version: json['version'] as int?,
        pendingConflictIds: (json['pendingConflictIds'] as List?)?.cast<String>() ?? const [],
        deleted: json['deleted'] as bool,
        data: Map<String, dynamic>.from(json['data'] as Map),
        createdOnDevice: json['createdOnDevice'] == null ? null : DateTime.parse(json['createdOnDevice'] as String),
      );

  final String table;
  final String id;

  /// The area the record is filed under (M1 FE-3).
  final String? areaId;
  final int serverSeq;

  /// The record's version on the server (M3 FE-2).
  final int? version;
  final List<String> pendingConflictIds;
  final bool deleted;
  final Map<String, dynamic> data;
  final DateTime? createdOnDevice;
}

class PullPage {
  PullPage(this.records, this.nextSince, this.hasMore);

  final List<PulledRecord> records;
  final int nextSince;
  final bool hasMore;
}

/// Tokens and profile from an activation, sign-in or refresh (M1 FE-2).
class AuthTokens {
  AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.supervisors = const [],
    this.activationSecret,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    // The phone's activation number comes beside the profile (M2 FE-1).
    user: SessionUser.fromJson({
      ...Map<String, dynamic>.from(json['user'] as Map),
      'activationNumber': json['activationNumber'],
    }),
    supervisors: [
      for (final s in (json['supervisors'] as List? ?? const []))
        Supervisor.fromJson(Map<String, dynamic>.from(s as Map)),
    ],
    activationSecret: json['activationSecret'] as String?,
  );

  final String accessToken;
  final String refreshToken;
  final SessionUser user;

  /// The supervisors of the LHW's area with a phone number (emergency call).
  final List<Supervisor> supervisors;

  /// Sent once, by activation: the secret that checks PIN-reset reply codes.
  final String? activationSecret;
}

/// What the server knows about an emergency alert (M5 FE-5).
class AlertStatus {
  AlertStatus({this.receivedAt, this.acknowledgement});

  factory AlertStatus.fromJson(Map<String, dynamic> json) {
    final receivedAt = json['receivedAt'] as String?;
    final ack = json['acknowledgement'] as Map?;
    return AlertStatus(
      receivedAt: receivedAt == null ? null : DateTime.parse(receivedAt),
      acknowledgement: ack == null
          ? null
          : (id: ack['id'] as String, method: ack['method'] as String, at: DateTime.parse(ack['acknowledgedAt'] as String)),
    );
  }

  /// When the Internet option reached the server; null when the alert only synced.
  final DateTime? receivedAt;
  final ({String id, String method, DateTime at})? acknowledgement;
}

/// The `/auth`, `/sync` and phone `/alerts` endpoints (docs/openapi.yaml).
class SyncApi {
  SyncApi({http.Client? client, this.baseUrl = apiBaseUrl}) : _client = client ?? http.Client();

  final http.Client _client;

  /// The API address, ending in `/api/v1`. Only a test build changes it after
  /// start (AppServices.setServerAddress).
  String baseUrl;

  static const Duration _timeout = Duration(seconds: 30);

  /// Images and reports on a slow network.
  static const Duration _fileTimeout = Duration(minutes: 2);

  /// M1 FE-2: activates this phone with the admin's one-time activation code
  /// and signs in. The answer carries the activation secret, once.
  Future<AuthTokens> activate(String username, String password, {required String code, required String deviceId}) async {
    final body = await _send(
      'POST',
      '/auth/activate',
      body: {'username': username, 'password': password, 'activationCode': code, 'deviceId': deviceId},
    );
    return AuthTokens.fromJson(body);
  }

  /// Signs in again with the password on this activated phone, when its
  /// refresh token no longer works (for example after a password reset).
  Future<AuthTokens> login(String username, String password, {required String deviceId}) async {
    final body = await _send(
      'POST',
      '/auth/login',
      body: {'username': username, 'password': password, 'deviceId': deviceId},
    );
    return AuthTokens.fromJson(body);
  }

  /// Swaps a refresh token for a new pair; each refresh token works once.
  Future<AuthTokens> refresh(String refreshToken) async =>
      AuthTokens.fromJson(await _send('POST', '/auth/refresh', body: {'refreshToken': refreshToken}));

  /// Revokes the refresh token (sign-out).
  Future<void> logout(String refreshToken) => _send('POST', '/auth/logout', body: {'refreshToken': refreshToken});

  /// Pushes outbox payloads; returns the server's result for each record.
  Future<List<Map<String, dynamic>>> push(String token, String deviceId, List<Map<String, dynamic>> records) async {
    final body = await _send('POST', '/sync/push', token: token, body: {'deviceId': deviceId, 'records': records});
    return (body['results'] as List).map((r) => Map<String, dynamic>.from(r as Map)).toList();
  }

  Future<PullPage> pull(String token, int since, {int limit = 100}) async {
    final body = await _send('GET', '/sync/pull?since=$since&limit=$limit', token: token);
    return PullPage(
      (body['records'] as List).map((r) => PulledRecord.fromJson(Map<String, dynamic>.from(r as Map))).toList(),
      body['nextSince'] as int,
      body['hasMore'] as bool,
    );
  }

  /// M3 FE-2: the referral facilities, escalation contacts, campaign rounds and
  /// Clinical Rules Table for the LHW's area. With [have], an unchanged
  /// configuration comes back as its hash only (`unchanged: true`).
  Future<Map<String, dynamic>> config(String token, {String? have}) =>
      _send('GET', have == null ? '/sync/config' : '/sync/config?have=$have', token: token);

  /// M5 FE-2: raises a pushed alert through the Internet option; the answer is
  /// the server's receipt.
  Future<AlertStatus> raiseAlert(String token, String alertId) async =>
      AlertStatus.fromJson(await _send('POST', '/alerts/$alertId/raise', token: token));

  /// M5 FE-5: whether the supervisor has acknowledged the alert.
  Future<AlertStatus> alertStatus(String token, String alertId) async =>
      AlertStatus.fromJson(await _send('GET', '/alerts/$alertId/status', token: token));

  /// M6 FE-2: the image of a health report whose data the server already has.
  Future<void> uploadReportImage(String token, String documentId, Uint8List jpeg) async {
    final request = http.Request('PUT', Uri.parse('$baseUrl/sync/documents/$documentId/image'))
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Content-Type'] = 'image/jpeg'
      ..bodyBytes = jpeg;
    _json(await http.Response.fromStream(await _client.send(request)).timeout(_fileTimeout));
  }

  /// M6 FE-3: the bilingual progress report of a synced pregnancy, as a PDF.
  Future<Uint8List> progressReport(String token, String pregnancyId) async {
    final request = http.Request('GET', Uri.parse('$baseUrl/sync/pregnancies/$pregnancyId/progress-report'))
      ..headers['Authorization'] = 'Bearer $token';
    final response = await http.Response.fromStream(await _client.send(request)).timeout(_fileTimeout);
    if (response.statusCode >= 400) _json(response);
    return response.bodyBytes;
  }

  Future<Map<String, dynamic>> _send(String method, String path, {String? token, Object? body}) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    return _json(await http.Response.fromStream(await _client.send(request).timeout(_timeout)));
  }

  static Map<String, dynamic> _json(http.Response response) {
    // Always UTF-8: Urdu text would be garbled if a response came without a charset.
    final text = utf8.decode(response.bodyBytes);
    final decoded = text.isEmpty ? <String, dynamic>{} : jsonDecode(text) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      final error = (decoded['error'] as Map?) ?? const {};
      throw ApiException(response.statusCode, (error['code'] ?? 'HTTP_${response.statusCode}') as String, (error['message'] ?? '') as String);
    }
    return decoded;
  }
}
