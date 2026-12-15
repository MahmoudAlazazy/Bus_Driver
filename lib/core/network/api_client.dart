import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../storage/session_store.dart';
import 'api_config.dart';

/// One API failure, carrying the server's own code so screens can react to
/// `driver_not_approved`, `account_suspended` and so on instead of showing a
/// generic message.
class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message);

  final int statusCode;
  final String code;
  final String message;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Thin JSON client over the Wasalni API: bearer token, envelope unwrapping,
/// refresh on 401, and the signed-in driver kept in secure storage between
/// launches.
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl, SessionStore? sessionStore})
      : _http = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.apiPrefix,
        _store = sessionStore ?? SessionStore();

  final http.Client _http;
  final String _baseUrl;
  final SessionStore _store;

  static const _accessKey = 'wasalni_access_token';
  static const _refreshKey = 'wasalni_refresh_token';
  static const _userKey = 'wasalni_user';

  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _user;

  Map<String, dynamic>? get user => _user;
  bool get isSignedIn => (_accessToken ?? '').isNotEmpty;

  /// Reads the saved session back when the app starts.
  Future<void> restore() async {
    _accessToken = await _store.read(_accessKey);
    _refreshToken = await _store.read(_refreshKey);
    final rawUser = await _store.read(_userKey);
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        _user = jsonDecode(rawUser) as Map<String, dynamic>;
      } catch (_) {
        _user = null;
      }
    }
  }

  /// The refresh token of the current session, so signing out can end it on the
  /// server as well as on this phone.
  String? get refreshToken => _refreshToken;

  Future<void> saveSession(Map<String, dynamic> payload) async {
    _accessToken = payload['access_token'] as String?;
    _refreshToken = payload['refresh_token'] as String?;
    _user = payload['user'] as Map<String, dynamic>?;
    if (_accessToken != null) await _store.write(_accessKey, _accessToken!);
    if (_refreshToken != null) await _store.write(_refreshKey, _refreshToken!);
    if (_user != null) await _store.write(_userKey, jsonEncode(_user));
  }

  Future<void> clearSession() async {
    _accessToken = null;
    _refreshToken = null;
    _user = null;
    await _store.delete(_accessKey);
    await _store.delete(_refreshKey);
    await _store.delete(_userKey);
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    bool retry = true,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final headers = <String, String>{
      'accept': 'application/json',
      if (body != null) 'content-type': 'application/json',
      if ((_accessToken ?? '').isNotEmpty)
        'authorization': 'Bearer $_accessToken',
    };

    late http.Response response;
    try {
      response = await _http
          .send(
            http.Request(method, uri)
              ..headers.addAll(headers)
              ..body = body == null ? '' : jsonEncode(body),
          )
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 45));
    } on SocketException catch (error) {
      throw ApiException(0, 'network_error', 'مفيش اتصال بالإنترنت: ${error.message}');
    } on HttpException catch (error) {
      throw ApiException(0, 'network_error', error.message);
    }

    final decoded = _decode(response.body);
    if (response.statusCode == 401 && retry && (_refreshToken ?? '').isNotEmpty) {
      if (await _refresh()) {
        return _send(method, path, body: body, query: query, retry: false);
      }
      await clearSession();
    }
    if (response.statusCode >= 400) {
      final error = decoded['error'] as Map<String, dynamic>?;
      throw ApiException(
        response.statusCode,
        (error?['code'] as String?) ?? 'request_failed',
        (error?['message'] as String?) ?? 'حصل خطأ، جرّب تاني',
      );
    }
    final data = decoded['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{'data': data};
  }

  Map<String, dynamic> _decode(String body) {
    if (body.isEmpty) return const {};
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  Future<bool> _refresh() async {
    try {
      final response = await _http.post(
        Uri.parse('$_baseUrl/auth/refresh'),
        headers: const {'content-type': 'application/json'},
        body: jsonEncode({'refresh_token': _refreshToken}),
      );
      if (response.statusCode != 200) return false;
      final data = _decode(response.body)['data'] as Map<String, dynamic>?;
      if (data == null) return false;
      await saveSession(data);
      return true;
    } catch (_) {
      return false;
    }
  }
}
