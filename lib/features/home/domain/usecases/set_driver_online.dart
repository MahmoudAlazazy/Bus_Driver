import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/driver_repository.dart';

/// Puts the driver on or off duty.
final class SetDriverOnline implements UseCase<bool, bool> {
  const SetDriverOnline(this._repository);
  final DriverRepository _repository;

  @override
  Future<Either<Failure, bool>> call(bool online) async {
    try {
      return Right(await _repository.setOnline(online));
    } on ApiException catch (error) {
      return Left(ServerFailure(error.message));
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}
