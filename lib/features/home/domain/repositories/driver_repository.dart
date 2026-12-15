import '../../../profile/domain/entities/past_ride.dart';
import '../entities/driver_home.dart';

abstract interface class DriverRepository {
  /// The driver's own dashboard: status, current trip, waiting requests, today.
  Future<DriverHome> home();

  /// Goes on or off duty.
  Future<bool> setOnline(bool online);

  /// Sends the bus position the passenger tracker reads.
  Future<void> pushLocation({required double lat, required double lng, double? heading, double? speedMps});

  /// Answers a waiting request.
  Future<void> answerRequest(String requestId, {required bool accept});

  /// Moves the current trip forward.
  /// Finished trips, newest first.
  Future<List<PastRide>> pastRides({int page = 1});

  Future<void> startTrip(String tripId);
  Future<void> completeTrip(String tripId);
}
