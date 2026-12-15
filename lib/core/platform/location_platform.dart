import 'package:flutter/services.dart';

/// The two phone-level switches the location stream needs and the geolocator
/// plugin does not cover: the battery-optimisation exemption that lets Android
/// keep the stream alive, and the notification permission its foreground
/// notification needs in order to be visible.
class LocationPlatform {
  const LocationPlatform([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel(name);

  static const name = 'wasalni/driver_location';

  final MethodChannel _channel;

  /// True when the phone will not put the app to sleep for battery reasons.
  /// True on iOS and in tests, where there is no such switch.
  Future<bool> isIgnoringBatteryOptimizations() async =>
      await _ask<bool>('isIgnoringBatteryOptimizations') ?? true;

  /// Shows Android's own "let this app run in the background" prompt.
  Future<bool> requestBatteryExemption() async =>
      await _ask<bool>('requestIgnoreBatteryOptimizations') ?? false;

  /// Android 13+ hides the foreground notification without this.
  Future<bool> requestNotificationPermission() async =>
      await _ask<bool>('requestNotificationPermission') ?? true;

  Future<T?> _ask<T>(String method) async {
    try {
      return await _channel.invokeMethod<T>(method);
    } on MissingPluginException {
      // A host test, or a platform that has no such switch.
      return null;
    } on PlatformException {
      return null;
    }
  }
}
