import 'dart:async';

import 'package:busdriver/core/network/api_client.dart';
import 'package:busdriver/core/platform/location_platform.dart';
import 'package:busdriver/core/storage/local_storage.dart';
import 'package:busdriver/features/chat/domain/entities/chat_thread.dart';
import 'package:busdriver/features/home/data/driver_location_sender.dart';
import 'package:busdriver/features/home/data/driver_location_service.dart';
import 'package:busdriver/features/home/data/location_gate.dart';
import 'package:busdriver/features/home/domain/entities/driver_home.dart';
import 'package:busdriver/features/home/domain/entities/location_tracking_state.dart';
import 'package:busdriver/features/home/domain/entities/route_station.dart';
import 'package:busdriver/features/home/domain/repositories/driver_repository.dart';
import 'package:busdriver/features/notifications/domain/entities/driver_notification.dart';
import 'package:busdriver/features/profile/domain/entities/past_ride.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

/// Records every position the app posts, so a test can say how many reached
/// the API and with what.
class _RecordingRepository implements DriverRepository {
  final List<Map<String, double?>> pushed = [];
  Object? failWith;

  @override
  Future<void> pushLocation({
    required double lat,
    required double lng,
    double? heading,
    double? speedMps,
  }) async {
    final error = failWith;
    if (error != null) throw error;
    pushed.add({'lat': lat, 'lng': lng, 'heading': heading, 'speed': speedMps});
  }

  @override
  Future<DriverHome> home() async => throw UnimplementedError();
  @override
  Future<bool> setOnline(bool online) async => throw UnimplementedError();
  @override
  Future<void> answerRequest(String requestId, {required bool accept}) async =>
      throw UnimplementedError();
  @override
  Future<List<ChatThread>> threads() async => const [];
  @override
  Future<List<ChatMessage>> threadMessages(String threadId) async => const [];
  @override
  Future<ChatMessage> sendMessage(String threadId, String body) async =>
      throw UnimplementedError();
  @override
  Future<void> markThreadRead(String threadId) async {}
  @override
  Future<List<RouteStation>> routeStations(String routeId) async => const [];
  @override
  Future<List<DriverNotification>> notifications() async => const [];
  @override
  Future<void> markRead(String notificationId) async {}
  @override
  Future<void> markAllRead() async {}
  @override
  Future<List<PastRide>> pastRides({int page = 1}) async => const [];
  @override
  Future<void> startTrip(String tripId) async {}
  @override
  Future<void> completeTrip(String tripId) async {}
}

class _Session extends ApiClient {
  _Session({required this.signedIn});
  final bool signedIn;
  @override
  bool get isSignedIn => signedIn;
}

class _Gate implements LocationGate {
  _Gate({
    this.enabled = true,
    this.permission = LocationPermission.always,
    this.afterRequest,
  });

  bool enabled;
  LocationPermission permission;
  final LocationPermission? afterRequest;
  int requests = 0;
  bool settingsOpened = false;

  @override
  Future<bool> serviceEnabled() async => enabled;
  @override
  Future<LocationPermission> check() async => permission;
  @override
  Future<LocationPermission> request() async {
    requests++;
    if (afterRequest != null) permission = afterRequest!;
    return permission;
  }

  @override
  Future<bool> openAppSettings() async {
    settingsOpened = true;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    settingsOpened = true;
    return true;
  }
}

class _Memory implements LocalStorage {
  final Map<String, Object> _values = {};

  @override
  bool? getBool(String key) => _values[key] as bool?;
  @override
  String? getString(String key) => _values[key] as String?;
  @override
  Future<bool> setBool(String key, bool value) async {
    _values[key] = value;
    return true;
  }

  @override
  Future<bool> setString(String key, String value) async {
    _values[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _values.remove(key);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingRepository repository;
  late _Gate gate;
  late _Memory storage;
  late StreamController<DriverFix> fixes;
  late DriverLocationService service;

  DriverLocationService build({bool signedIn = true}) => DriverLocationService(
    repository: repository,
    api: _Session(signedIn: signedIn),
    storage: storage,
    gate: gate,
    platform: const LocationPlatform(
      MethodChannel('wasalni/driver_location_test'),
    ),
    fixes: fixes.stream,
    retryEvery: const Duration(hours: 1),
  );

  setUp(() {
    repository = _RecordingRepository();
    gate = _Gate();
    storage = _Memory();
    fixes = StreamController<DriverFix>.broadcast();
    service = build();
  });

  tearDown(() {
    service.detach();
    fixes.close();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('streams the position the whole time the app is open, trip or no trip',
      () async {
    service.attach();
    await settle();
    expect(service.state.value.status, LocationTrackingStatus.live);

    // Two fixes a couple of metres apart inside the same three seconds: the
    // throttle keeps one push, so a parked bus does not hammer the API.
    fixes.add(const DriverFix(lat: 26.5591, lng: 31.6948, heading: 90));
    await settle();
    fixes.add(const DriverFix(lat: 26.55911, lng: 31.69481, heading: 90));
    await settle();
    expect(repository.pushed.length, 1);
    expect(service.state.value.pushes, 1);
    expect(service.state.value.lastFixAt, isNotNull);

    // A real move always goes out.
    fixes.add(const DriverFix(lat: 26.5601, lng: 31.6958, heading: 92));
    await settle();
    expect(repository.pushed.length, 2);
    expect(repository.pushed.last['heading'], 92);
  });

  test('starts with no trip running, and posts no trip id of its own',
      () async {
    service.attach();
    await settle();
    expect(service.state.value.isLive, isTrue);
    expect(repository.pushed, isEmpty);
    fixes.add(const DriverFix(lat: 26.5591, lng: 31.6948));
    await settle();
    expect(repository.pushed.length, 1);
    expect(repository.pushed.single.keys.contains('trip_id'), isFalse);
  });

  test('reports a refused permission and does not run the stream', () async {
    gate.permission = LocationPermission.denied;
    service.attach();
    await settle();
    expect(service.state.value.status, LocationTrackingStatus.denied);
    expect(service.state.value.canAsk, isTrue);
    fixes.add(const DriverFix(lat: 26.5591, lng: 31.6948));
    await settle();
    expect(repository.pushed, isEmpty);
  });

  test('asks for background location as a second request, and says when it is missing',
      () async {
    gate = _Gate(
      permission: LocationPermission.denied,
      afterRequest: LocationPermission.whileInUse,
    );
    service = build();
    service.attach();
    final outcome = await service.requestPermissions();
    expect(gate.requests, 2);
    expect(outcome, LocationPermissionOutcome.backgroundMissing);
  });

  test('comes back by itself after the phone stops the stream', () async {
    service.attach();
    await settle();
    expect(service.state.value.isLive, isTrue);
    // The OS or the driver takes it down.
    gate.permission = LocationPermission.deniedForever;
    await service.reconcile();
    expect(service.state.value.status, LocationTrackingStatus.denied);
    expect(service.state.value.canAsk, isFalse);
    // The driver switches the permission back on and returns to the app.
    gate.permission = LocationPermission.always;
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await settle();
    expect(service.state.value.isLive, isTrue);
    fixes.add(const DriverFix(lat: 26.5591, lng: 31.6948));
    await settle();
    expect(repository.pushed.length, 1);
  });

  test('says so when location is switched off on the phone', () async {
    gate = _Gate(enabled: false);
    service = build();
    service.attach();
    await settle();
    expect(service.state.value.status, LocationTrackingStatus.serviceOff);
    expect(service.state.value.label, 'لوكيشن الموبايل مقفول');
    fixes.add(const DriverFix(lat: 26.5591, lng: 31.6948));
    await settle();
    expect(repository.pushed, isEmpty);
  });

  test('reports a dead session and stops sending', () async {
    service = build(signedIn: false);
    service.attach();
    await settle();
    expect(service.state.value.status, LocationTrackingStatus.signedOut);
    fixes.add(const DriverFix(lat: 26.5591, lng: 31.6948));
    await settle();
    expect(repository.pushed, isEmpty);
  });

  test('tells the driver when a push fails instead of hiding it', () async {
    repository.failWith = ApiException(500, 'internal', 'الخادم مش راضي');
    service.attach();
    await settle();
    fixes.add(const DriverFix(lat: 26.5591, lng: 31.6948));
    await settle();
    expect(service.state.value.status, LocationTrackingStatus.failed);
    expect(service.state.value.label, 'اللوكيشن وقف');
  });

  test('a lost session ends the stream on the spot', () async {
    repository.failWith = ApiException(401, 'unauthorized', 'الجلسة انتهت');
    service.attach();
    await settle();
    fixes.add(const DriverFix(lat: 26.5591, lng: 31.6948));
    await settle();
    expect(service.state.value.status, LocationTrackingStatus.signedOut);
  });
}
