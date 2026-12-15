import 'dart:async';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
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

/// Posts the bus position to the API and does nothing else: it does not decide
/// when to run. [DriverLocationService] keeps it up for the whole time the app
/// is open, so no trip, screen or cubit can end it.
///
/// The device produces a fix about every second; this keeps the network traffic
/// and the battery sane by only posting when the bus actually moved
/// [minDistanceMeters] or [maxGapSeconds] passed, which is what a moving
/// vehicle needs and a parked one does not.
class DriverLocationSender {
  DriverLocationSender({
    required DriverRepository repository,
    Stream<DriverFix>? fixes,
    this.minDistanceMeters = 8,
    this.maxGapSeconds = 3,
  }) : _repository = repository,
       _fixes = fixes;

  final DriverRepository _repository;

  /// An injected stream means the caller owns the position source (tests, and
  /// any future native source); the device stream is used otherwise.
  final Stream<DriverFix>? _fixes;

  final double minDistanceMeters;
  final int maxGapSeconds;

  /// Called after a position reached the server.
  void Function(DriverFix fix)? onSent;

  /// Called when a push failed, with the error the API answered.
  void Function(Object error)? onFailure;

  StreamSubscription<DriverFix>? _subscription;
  DriverFix? _lastSent;
  DateTime? _lastSentAt;

  bool get running => _subscription != null;

  /// Opens the position stream. Calling it while it is running is a no-op.
  void start() {
    if (running) return;
    _subscription = (_fixes ?? _deviceFixes()).listen(
      _send,
      onError: (Object error) => onFailure?.call(error),
    );
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _lastSent = null;
    _lastSentAt = null;
  }

  Stream<DriverFix> _deviceFixes() => Geolocator.getPositionStream(
    locationSettings: _settings(),
  ).map(
    (position) => DriverFix(
      lat: position.latitude,
      lng: position.longitude,
      heading: position.heading.isFinite ? position.heading : null,
      speedMps: position.speed.isFinite && position.speed >= 0 ? position.speed : null,
    ),
  );

  /// The stream the phone is asked for. On Android the geolocator plugin runs
  /// it as a foreground service with a persistent notification, which is what
  /// keeps it alive with the screen off and the app in the background; on iOS
  /// it is background location updates that do the same job.
  LocationSettings _settings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
        intervalDuration: const Duration(seconds: 2),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'حساب السائق',
          notificationText: 'موقع الأتوبيس بيتبعت للركاب طول ما التطبيق مفتوح',
          notificationChannelName: 'تتبع الموقع',
          notificationIcon: AndroidResource(name: 'ic_launcher', defType: 'mipmap'),
          enableWakeLock: true,
          setOngoing: true,
          color: Color(0xFFF97316),
        ),
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
        allowBackgroundLocationUpdates: true,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
        activityType: ActivityType.automotiveNavigation,
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
  }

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
      onSent?.call(fix);
    } catch (error) {
      // A dropped push is not worth losing the stream over: the next fix
      // retries, and the service reports the failure to the driver.
      onFailure?.call(error);
    }
  }
}
