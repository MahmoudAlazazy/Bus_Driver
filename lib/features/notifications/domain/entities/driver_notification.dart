/// One message the server sent this driver.
class DriverNotification {
  const DriverNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    this.createdAt,
    this.minutesAgo,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final bool read;
  final DateTime? createdAt;
  final int? minutesAgo;
}
