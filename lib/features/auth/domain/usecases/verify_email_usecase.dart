import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class VerifyEmailParams {
  const VerifyEmailParams({required this.email, required this.code});
  final String email;
  final String code;
}

/// Confirms the emailed code and returns the signed-in driver.
final class VerifyEmailUseCase implements UseCase<UserEntity, VerifyEmailParams> {
  const VerifyEmailUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(VerifyEmailParams params) =>
      _repository.verifyEmail(email: params.email, code: params.code);
}
