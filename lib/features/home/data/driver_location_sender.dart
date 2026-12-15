import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../domain/repositories/driver_repository.dart';

/// One position the bus is at.
class DriverFix {
  const DriverFix({required this.lat, required this.lng, this.heading, this.speedMps});
  final double lat;
  final double lng;
  final double? heading;
  final double? speedMps;
}

/// Streams the bus position to the API while the driver has a trip running.
///
/// The device produces a fix about every second; this keeps the network traffic
/// sane by only posting when the bus actually moved [minDistanceMeters] or
/// [maxGapSeconds] passed, which is what a moving vehicle needs and a parked one
/// does not. It stops by itself when there is no active trip, so the GPS is not
/// left running for nothing.
class DriverLocationSender {
  DriverLocationSender({
    required DriverRepository repository,
    Stream<DriverFix>? fixes,
    this.minDistanceMeters = 8,
    this.maxGapSeconds = 3,
  }) : _repository = repository,
       _fixes = fixes;

  final DriverRepository _repository;
  final Stream<DriverFix>? _fixes;
  final double minDistanceMeters;
  final int maxGapSeconds;

  StreamSubscription<DriverFix>? _subscription;
  DriverFix? _lastSent;
  DateTime? _lastSentAt;
  String? _tripId;

  bool get running => _subscription != null;

  /// Asks for location permission once. False when the driver said no or the
  /// phone has location switched off.
  Future<bool> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// Starts streaming for [tripId]. Calling it again for the same trip is a
  /// no-op; a different trip restarts the stream on the new trip.
  Future<bool> start({required String tripId}) async {
    if (running && _tripId == tripId) return true;
    stop();
    // An injected stream means the caller already owns the position source
    // (tests and any future background service), so no device permission.
    if (_fixes == null && !await ensurePermission()) return false;
    _tripId = tripId;
    final stream = _fixes ?? _deviceFixes();
    _subscription = stream.listen(_send, onError: (_) {});
    return true;
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _tripId = null;
    _lastSent = null;
    _lastSentAt = null;
  }

  Stream<DriverFix> _deviceFixes() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    ),
  ).map(
    (position) => DriverFix(
      lat: position.latitude,
      lng: position.longitude,
      heading: position.heading.isFinite ? position.heading : null,
      speedMps: position.speed.isFinite && position.speed >= 0 ? position.speed : null,
    ),
  );

  Future<void> _send(DriverFix fix) async {
    final last = _lastSent;
    final lastAt = _lastSentAt;
    final moved = last == null
        ? double.infinity
        : Geolocator.distanceBetween(last.lat, last.lng, fix.lat, fix.lng);
    final waited = lastAt == null
        ? maxGapSeconds + 1
        : DateTime.now().difference(lastAt).inSeconds;
    if (moved < minDistanceMeters && waited < maxGapSeconds) return;
    try {
      await _repository.pushLocation(
        lat: fix.lat,
        lng: fix.lng,
        heading: fix.heading,
        speedMps: fix.speedMps,
      );
      _lastSent = fix;
      _lastSentAt = DateTime.now();
    } catch (_) {
      // A dropped push is not worth losing the stream over; the next fix retries.
    }
  }
}
