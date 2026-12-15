import 'dart:convert';

import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

/// Signs a driver in against the real API: the token and the user come from the
/// server, and the session is kept so the app opens signed in.
final class AuthApiRemoteDataSource implements AuthRemoteDataSource {
  AuthApiRemoteDataSource(this._api);

  final ApiClient _api;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/auth/login',
      body: {'email': email.trim(), 'password': password},
    );
    await _api.saveSession(data);
    return UserModel.fromJson(_user(data));
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final data = await _api.post(
      '/auth/register',
      body: {
        'role': 'driver',
        'full_name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
      },
    );
    await _api.saveSession(data);
    return UserModel.fromJson(_user(data));
  }

  @override
  Future<UserModel> verifyEmail({
    required String email,
    required String code,
  }) async {
    final data = await _api.post(
      '/auth/verify-email',
      body: {'email': email.trim(), 'code': code.trim()},
    );
    await _api.saveSession(data);
    return UserModel.fromJson(_user(data));
  }

  @override
  Future<void> resendCode(String email) =>
      _api.post('/auth/resend-code', body: {'email': email.trim()});

  /// Ends the session on the server too: the API revokes the session behind the
  /// token pair, so the access token this phone was holding is refused from the
  /// next request on. Signing out on the phone works even with no network.
  @override
  Future<void> logout() async {
    final refresh = _api.refreshToken;
    try {
      await _api.post('/auth/logout', body: {
        if (refresh != null && refresh.isNotEmpty) 'refresh_token': refresh,
      });
    } on ApiException {
      // Signing out locally must work even when the server call fails.
    }
    await _api.clearSession();
  }

  @override
  Future<UserModel> currentUser() async {
    final data = await _api.get('/auth/me');
    return UserModel.fromJson(_user(data));
  }

  @override
  Future<UserModel> updateProfile({String? fullName, String? phone}) async {
    final data = await _api.patch(
      '/auth/me',
      body: {
        if (fullName != null && fullName.trim().isNotEmpty) 'full_name': fullName.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      },
    );
    return UserModel.fromJson(_user(data));
  }

  @override
  Future<Map<String, String?>> applicationDocuments() async {
    final data = await _api.get('/driver/application');
    final application = data['application'] as Map<String, dynamic>?;
    if (application == null) return const {};
    const fields = [
      'national_id_front_url',
      'national_id_back_url',
      'license_front_url',
      'license_back_url',
      'photo_url',
    ];
    return {for (final field in fields) field: application[field] as String?};
  }

  @override
  Future<void> updateApplicationDocuments(Map<String, String> documents) async {
    await _api.patch('/driver/application/documents', body: documents);
  }

  @override
  Future<String> uploadDocument({
    required String filename,
    required String mimeType,
    required List<int> bytes,
  }) async {
    final data = await _api.post(
      '/uploads/base64',
      body: {
        'filename': filename,
        'mime_type': mimeType,
        'data_base64': base64Encode(bytes),
      },
    );
    final url = data['url'] as String?;
    if (url == null || url.isEmpty) {
      throw ApiException(0, 'upload_failed', 'مش قادر أرفع الملف، جرّب تاني');
    }
    return url;
  }

  @override
  Future<void> submitApplication({
    required String nationalIdFront,
    required String nationalIdBack,
    required String licenseFront,
    required String licenseBack,
    required String photo,
  }) async {
    await _api.post(
      '/driver/application',
      body: {
        'national_id_front_url': nationalIdFront,
        'national_id_back_url': nationalIdBack,
        'license_front_url': licenseFront,
        'license_back_url': licenseBack,
        'photo_url': photo,
      },
    );
  }

  Map<String, dynamic> _user(Map<String, dynamic> data) =>
      (data['user'] as Map<String, dynamic>?) ?? data;
}
