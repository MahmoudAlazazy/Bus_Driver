import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  });
  Future<void> logout();
}

final class InMemoryAuthRemoteDataSource implements AuthRemoteDataSource {
  UserModel? _currentUser;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    _currentUser = UserModel(
      id: 'driver-1',
      email: email,
      name: 'أحمد محمد علي',
    );
    return _currentUser!;
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _currentUser = UserModel(id: 'driver-1', email: email, name: name);
    return _currentUser!;
  }

  @override
  Future<void> logout() async => _currentUser = null;
}
