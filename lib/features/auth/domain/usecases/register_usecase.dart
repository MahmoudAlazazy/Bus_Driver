import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

final class RegisterUseCase implements UseCase<UserEntity, RegisterParams> {
  const RegisterUseCase(this._repository);
  final AuthRepository _repository;
  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams p) =>
      _repository.register(
        name: p.name,
        email: p.email,
        password: p.password,
        phone: p.phone,
      );
}

final class RegisterParams {
  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
  });
  final String name;
  final String email;
  final String password;
  final String phone;
}
