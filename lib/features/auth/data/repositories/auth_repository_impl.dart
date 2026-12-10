import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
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
  }) => _guard(
    () => _dataSource.register(name: name, email: email, password: password),
  );

  @override
  Future<Either<Failure, Unit>> logout() => _guard(() async {
    await _dataSource.logout();
    return unit;
  });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}
