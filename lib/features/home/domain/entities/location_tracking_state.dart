/// What the driver's position stream is doing right now.
enum LocationTrackingStatus {
  /// Nothing decided yet: the app has just started.
  idle,

  /// The stream is coming up.
  starting,

  /// The bus position is reaching the server.
  live,

  /// The driver has not allowed location.
  denied,

  /// Location is switched off on the phone itself.
  serviceOff,

  /// No driver is signed in, so there is nothing to report.
  signedOut,

  /// The stream broke and could not be put back.
  failed,
}

/// The state of the one thing that has to stay up for the whole time the app
/// is open: the bus's position going to the server.
class LocationTrackingState {
  const LocationTrackingState({
    this.status = LocationTrackingStatus.idle,
    this.detail = '',
    this.lastFixAt,
    this.pushes = 0,
    this.canAsk = true,
  });

  final LocationTrackingStatus status;

  /// The error text when something broke, empty otherwise.
  final String detail;

  /// When the last position reached the server.
  final DateTime? lastFixAt;

  /// How many positions reached the server since the app started.
  final int pushes;

  /// False when the phone will not show its permission dialog again, so the
  /// only way left to the driver is the app settings.
  final bool canAsk;

  bool get isLive => status == LocationTrackingStatus.live;

  /// The short line the driver reads when the stream is not doing its job.
  /// Empty while everything is fine, so the screen he designed is untouched.
  String get label => switch (status) {
    LocationTrackingStatus.denied => 'اللوكيشن مقفول',
    LocationTrackingStatus.serviceOff => 'لوكيشن الموبايل مقفول',
    LocationTrackingStatus.failed => 'اللوكيشن وقف',
    LocationTrackingStatus.starting => 'بنشغّل اللوكيشن',
    _ => '',
  };

  LocationTrackingState copyWith({
    LocationTrackingStatus? status,
    String? detail,
    DateTime? lastFixAt,
    int? pushes,
    bool? canAsk,
  }) => LocationTrackingState(
    status: status ?? this.status,
    detail: detail ?? this.detail,
    lastFixAt: lastFixAt ?? this.lastFixAt,
    pushes: pushes ?? this.pushes,
    canAsk: canAsk ?? this.canAsk,
  );
}
