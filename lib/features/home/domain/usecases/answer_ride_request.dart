import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/driver_repository.dart';

final class AnswerRideRequestParams {
  const AnswerRideRequestParams({required this.requestId, required this.accept});
  final String requestId;
  final bool accept;
}

/// Accepts or declines a passenger waiting for this driver.
final class AnswerRideRequest implements UseCase<void, AnswerRideRequestParams> {
  const AnswerRideRequest(this._repository);
  final DriverRepository _repository;

  @override
  Future<Either<Failure, void>> call(AnswerRideRequestParams params) async {
    try {
      await _repository.answerRequest(params.requestId, accept: params.accept);
      return const Right(null);
    } on ApiException catch (error) {
      return Left(ServerFailure(error.message));
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}
