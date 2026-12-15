/// One finished trip from the driver's history, with the riders who were on it.
class PastRide {
  const PastRide({
    required this.id,
    required this.routeName,
    required this.routeCode,
    required this.seatsTaken,
    required this.seatsTotal,
    this.startedAt,
    this.endedAt,
    this.riders = const [],
  });

  final String id;
  final String routeName;
  final String routeCode;
  final int seatsTaken;
  final int seatsTotal;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final List<PastRider> riders;
}

class PastRider {
  const PastRider({
    required this.name,
    required this.pickupLabel,
    required this.isStudent,
  });

  final String name;
  final String pickupLabel;
  final bool isStudent;
}
