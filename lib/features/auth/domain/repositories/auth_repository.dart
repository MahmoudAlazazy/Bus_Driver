import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  });
  Future<Either<Failure, UserEntity>> verifyEmail({
    required String email,
    required String code,
  });
  Future<Either<Failure, Unit>> resendCode(String email);
  Future<Either<Failure, Unit>> logout();

  /// The driver the stored session belongs to, or a failure when it is gone.
  Future<Either<Failure, UserEntity>> currentUser();
}
