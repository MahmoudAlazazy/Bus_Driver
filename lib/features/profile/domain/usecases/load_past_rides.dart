import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../home/domain/repositories/driver_repository.dart';
import '../entities/past_ride.dart';

/// The driver's finished trips.
final class LoadPastRides implements UseCase<List<PastRide>, NoParams> {
  const LoadPastRides(this._repository);
  final DriverRepository _repository;

  @override
  Future<Either<Failure, List<PastRide>>> call(NoParams params) async {
    try {
      return Right(await _repository.pastRides());
    } on ApiException catch (error) {
      return Left(ServerFailure(error.message));
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}
