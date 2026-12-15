import '../../../chat/domain/entities/chat_thread.dart';
import '../../../notifications/domain/entities/driver_notification.dart';
import '../../../profile/domain/entities/past_ride.dart';
import '../entities/driver_home.dart';
import '../entities/route_station.dart';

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
  /// The driver's conversations, newest first.
  Future<List<ChatThread>> threads();

  /// The messages of one conversation, oldest first.
  Future<List<ChatMessage>> threadMessages(String threadId);

  /// Sends a message and returns it as the server stored it.
  Future<ChatMessage> sendMessage(String threadId, String body);

  /// Marks a conversation read.
  Future<void> markThreadRead(String threadId);

  /// The stations of one route, in order.
  Future<List<RouteStation>> routeStations(String routeId);

  /// The driver's notifications, newest first.
  Future<List<DriverNotification>> notifications();

  /// Marks one notification read, or all of them.
  Future<void> markRead(String notificationId);
  Future<void> markAllRead();

  /// Finished trips, newest first.
  Future<List<PastRide>> pastRides({int page = 1});

  Future<void> startTrip(String tripId);
  Future<void> completeTrip(String tripId);
}
