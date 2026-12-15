/// One stop on the route the driver is running.
class RouteStation {
  const RouteStation({
    required this.name,
    required this.lat,
    required this.lng,
    this.sequence = 0,
  });

  final String name;
  final double lat;
  final double lng;
  final int sequence;
}
