import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/driver_repository.dart';

final class StartTrip implements UseCase<void, String> {
  const StartTrip(this._repository);
  final DriverRepository _repository;

  @override
  Future<Either<Failure, void>> call(String tripId) async {
    try {
      await _repository.startTrip(tripId);
      return const Right(null);
    } on ApiException catch (error) {
      return Left(ServerFailure(error.message));
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}
