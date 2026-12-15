import 'package:geolocator/geolocator.dart';

/// The questions about the phone's own location settings. They live behind
/// this interface so the stream can be reasoned about, and tested, without a
/// device in hand.
abstract interface class LocationGate {
  Future<bool> serviceEnabled();
  Future<LocationPermission> check();
  Future<LocationPermission> request();
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();
}

/// The real phone, through the geolocator plugin.
final class DeviceLocationGate implements LocationGate {
  const DeviceLocationGate();

  @override
  Future<bool> serviceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermission> check() => Geolocator.checkPermission();

  @override
  Future<LocationPermission> request() => Geolocator.requestPermission();

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
