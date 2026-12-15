import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/network/api_client.dart';
import '../../../core/platform/location_platform.dart';
import '../../../core/storage/local_storage.dart';
import '../domain/entities/location_tracking_state.dart';
import '../domain/repositories/driver_repository.dart';
import 'driver_location_sender.dart';
import 'location_gate.dart';

/// How the phone answered when asked for location.
enum LocationPermissionOutcome {
  /// The driver allowed it all the time, which is what background streaming
  /// needs.
  granted,

  /// Location works while the app is on screen, but the phone has not allowed
  /// it in the background: the stream will die when the driver switches apps.
  backgroundMissing,

  /// The driver said no.
  denied,

  /// Location is switched off on the phone.
  serviceOff,
}

/// Keeps the bus position streaming for the whole time the app is open.
///
/// It owns the position stream, so nothing else can end it: a trip starting or
/// finishing changes nothing here, closing the home screen leaves it running,
/// and no cubit is involved. It starts as soon as a driver is signed in, stops
/// only when the session ends, and puts the stream back up whenever the OS or
/// the driver takes it down.
class DriverLocationService with WidgetsBindingObserver {
  DriverLocationService({
    required DriverRepository repository,
    required ApiClient api,
    required LocalStorage storage,
    LocationGate gate = const DeviceLocationGate(),
    LocationPlatform platform = const LocationPlatform(),
    Stream<DriverFix>? fixes,
    this.retryEvery = const Duration(seconds: 20),
  }) : _api = api,
       _storage = storage,
       _gate = gate,
       _platform = platform,
       _sender = DriverLocationSender(repository: repository, fixes: fixes);

  final ApiClient _api;
  final LocalStorage _storage;
  final LocationGate _gate;
  final LocationPlatform _platform;
  final DriverLocationSender _sender;

  /// How often the service checks that the stream is still where it should be.
  final Duration retryEvery;

  /// What the driver sees.
  final ValueNotifier<LocationTrackingState> state =
      ValueNotifier(const LocationTrackingState());

  /// Set once the driver has been told about battery optimisation, so the
  /// explanation is not repeated on every launch.
  static const batteryPromptKey = 'location_battery_prompt_shown';

  Timer? _retry;
  bool _attached = false;
  bool _working = false;

  /// Called once, when the app starts.
  void attach() {
    if (_attached) return;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
    _sender.onSent = _onSent;
    _sender.onFailure = _onFailure;
    _retry = Timer.periodic(retryEvery, (_) => reconcile());
    unawaited(reconcile());
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    _retry?.cancel();
    _retry = null;
    WidgetsBinding.instance.removeObserver(this);
    _sender.stop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    // Coming back to the foreground is the moment to put back a stream the
    // phone or the driver stopped while the app was away.
    if (lifecycle == AppLifecycleState.resumed) unawaited(reconcile());
  }

  /// Puts the stream where the session and the phone allow it to be. It never
  /// opens a permission dialog; only [requestPermissions] does that.
  Future<void> reconcile() async {
    if (!_attached || _working) return;
    if (!_api.isSignedIn) {
      _settle(LocationTrackingStatus.signedOut);
      return;
    }
    _working = true;
    try {
      if (!await _gate.serviceEnabled()) {
        _settle(LocationTrackingStatus.serviceOff);
        return;
      }
      final permission = await _gate.check();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _settle(
          LocationTrackingStatus.denied,
          canAsk: permission != LocationPermission.deniedForever,
        );
        return;
      }
      if (_sender.running) {
        _publish(LocationTrackingStatus.live);
        return;
      }
      _publish(LocationTrackingStatus.starting);
      _sender.start();
      _publish(LocationTrackingStatus.live);
    } on Exception catch (error) {
      _settle(LocationTrackingStatus.failed, detail: '$error');
    } finally {
      _working = false;
    }
  }

  /// Asks the phone for location, including "all the time", which Android only
  /// offers as a second and separate request after the first is granted.
  Future<LocationPermissionOutcome> requestPermissions() async {
    if (!await _gate.serviceEnabled()) {
      await reconcile();
      return LocationPermissionOutcome.serviceOff;
    }
    var permission = await _gate.check();
    if (permission == LocationPermission.denied) {
      permission = await _gate.request();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await reconcile();
      return LocationPermissionOutcome.denied;
    }
    if (permission == LocationPermission.whileInUse) {
      try {
        permission = await _gate.request();
      } on Exception {
        permission = LocationPermission.whileInUse;
      }
    }
    await _platform.requestNotificationPermission();
    await reconcile();
    return permission == LocationPermission.always
        ? LocationPermissionOutcome.granted
        : LocationPermissionOutcome.backgroundMissing;
  }

  /// True when the phone will let the stream run with the app in the
  /// background. True on iOS and in tests.
  Future<bool> batteryExempt() => _platform.isIgnoringBatteryOptimizations();

  /// Shows Android's own battery-optimisation prompt and remembers that the
  /// driver has been told, so it is not repeated on every launch.
  Future<bool> requestBatteryExemption() async {
    final allowed = await _platform.requestBatteryExemption();
    await _storage.setBool(batteryPromptKey, true);
    return allowed;
  }

  bool get batteryPromptShown => _storage.getBool(batteryPromptKey) ?? false;

  Future<bool> openAppSettings() => _gate.openAppSettings();

  Future<bool> openLocationSettings() => _gate.openLocationSettings();

  void _onSent(DriverFix fix) {
    final current = state.value;
    _publish(
      LocationTrackingStatus.live,
      lastFixAt: DateTime.now(),
      pushes: current.pushes + 1,
    );
  }

  void _onFailure(Object error) {
    // A dead session is the one failure that has to end the stream: there is
    // nobody left to send a position for.
    if (error is ApiException && error.isUnauthorized) {
      _settle(LocationTrackingStatus.signedOut);
      return;
    }
    _publish(LocationTrackingStatus.failed, detail: '$error');
  }

  void _settle(
    LocationTrackingStatus status, {
    String detail = '',
    bool canAsk = true,
  }) {
    _sender.stop();
    _publish(status, detail: detail, canAsk: canAsk);
  }

  void _publish(
    LocationTrackingStatus status, {
    String detail = '',
    bool canAsk = true,
    DateTime? lastFixAt,
    int? pushes,
  }) {
    state.value = state.value.copyWith(
      status: status,
      detail: detail,
      canAsk: canAsk,
      lastFixAt: lastFixAt,
      pushes: pushes,
    );
  }
}
