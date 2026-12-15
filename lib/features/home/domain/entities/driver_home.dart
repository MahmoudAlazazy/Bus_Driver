/// What the driver's home screen shows: whether he is online, the trip he is
/// on, the requests waiting for an answer and the numbers for today.
class DriverHome {
  const DriverHome({
    required this.isOnline,
    required this.tripsToday,
    required this.passengersToday,
    required this.unreadNotifications,
    required this.totalTrips,
    this.rating,
    this.lat,
    this.lng,
    this.currentTrip,
    this.incomingRequests = const [],
  });

  final bool isOnline;
  final int tripsToday;
  final int passengersToday;
  final int unreadNotifications;
  final int totalTrips;
  final double? rating;
  final double? lat;
  final double? lng;
  final DriverTrip? currentTrip;
  final List<IncomingRequest> incomingRequests;

  bool get hasTrip => currentTrip != null;
  bool get hasLocation => lat != null && lng != null;
}

/// The trip the driver is running now.
class DriverTrip {
  const DriverTrip({
    required this.id,
    required this.status,
    required this.routeId,
    required this.routeName,
    required this.routeCode,
    required this.plate,
    required this.seatsTotal,
    required this.seatsTaken,
    this.startedAt,
  });

  final String id;
  final String status;
  final String routeId;
  final String routeName;
  final String routeCode;
  final String plate;
  final int seatsTotal;
  final int seatsTaken;
  final String? startedAt;

  int get seatsAvailable => seatsTotal - seatsTaken;
}

/// A passenger waiting for this driver to accept.
class IncomingRequest {
  const IncomingRequest({
    required this.id,
    required this.passengerName,
    required this.pickupLabel,
    required this.passengersCount,
    this.dropoffLabel,
    this.fare,
    this.minutesAgo = 0,
    this.expiresInSeconds,
  });

  final String id;
  final String passengerName;
  final String pickupLabel;
  final String? dropoffLabel;
  final int passengersCount;
  final double? fare;
  final int minutesAgo;
  final int? expiresInSeconds;

  bool get isExpiring => (expiresInSeconds ?? 99) <= 10;
}
