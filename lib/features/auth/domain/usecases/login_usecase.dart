import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

final class LoginUseCase implements UseCase<UserEntity, LoginParams> {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;
  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) =>
      _repository.login(email: params.email, password: params.password);
}

final class LoginParams {
  const LoginParams({required this.email, required this.password});
  final String email;
  final String password;
}
