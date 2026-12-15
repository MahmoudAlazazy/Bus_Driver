import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/driver_home.dart';
import '../repositories/driver_repository.dart';

/// Everything the driver's home screen shows.
final class LoadDriverHome implements UseCase<DriverHome, NoParams> {
  const LoadDriverHome(this._repository);
  final DriverRepository _repository;

  @override
  Future<Either<Failure, DriverHome>> call(NoParams params) async {
    try {
      return Right(await _repository.home());
    } on ApiException catch (error) {
      return Left(ServerFailure(error.message));
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}
