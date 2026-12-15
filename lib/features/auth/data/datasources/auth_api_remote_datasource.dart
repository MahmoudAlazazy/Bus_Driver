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
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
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

  Map<String, dynamic> _user(Map<String, dynamic> data) =>
      (data['user'] as Map<String, dynamic>?) ?? data;
}
