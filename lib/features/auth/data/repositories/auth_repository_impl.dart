import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);
  final AuthRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) => _guard(() => _dataSource.login(email: email, password: password));

  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) => _guard(
    () => _dataSource.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
    ),
  );

  @override
  Future<Either<Failure, UserEntity>> verifyEmail({
    required String email,
    required String code,
  }) => _guard(() => _dataSource.verifyEmail(email: email, code: code));

  @override
  Future<Either<Failure, Unit>> resendCode(String email) => _guard(() async {
    await _dataSource.resendCode(email);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> logout() => _guard(() async {
    await _dataSource.logout();
    return unit;
  });

  @override
  Future<Either<Failure, UserEntity>> currentUser() =>
      _guard(_dataSource.currentUser);

  /// The server's own message reaches the screen; a driver who is not approved
  /// yet should read why, not a generic error.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on ApiException catch (error) {
      return Left(ServerFailure(error.message));
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}
