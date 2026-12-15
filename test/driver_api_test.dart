// Drives the driver app's own data layer against the deployed API with the real
// response bodies: login, home, a passenger request arriving, accept, decline.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:busdriver/core/network/api_client.dart';
import 'package:busdriver/features/auth/data/datasources/auth_api_remote_datasource.dart';
import 'package:busdriver/features/home/data/repositories/driver_api_repository.dart';

const _baseUrl = 'https://wasalni-api-65v8.onrender.com/api/v1';

Future<ApiClient> _signedIn(String email) async {
  final api = ApiClient(baseUrl: _baseUrl);
  await AuthApiRemoteDataSource(api).login(email: email, password: 'Wasalni!2026');
  return api;
}

/// A fresh passenger account: the driver data source always registers drivers,
/// so a passenger is created through the API directly here.
Future<ApiClient> _newPassenger(String name, String email, String phone) async {
  final api = ApiClient(baseUrl: _baseUrl);
  final created = await api.post(
    '/auth/register',
    body: {
      'role': 'passenger',
      'full_name': name,
      'email': email,
      'phone': phone,
      'password': 'Passenger!2026',
    },
  );
  await api.saveSession(created);
  return api;
}

Future<String> _newPassengerRequest(ApiClient passenger, String routeCode) async {
  final routes = await passenger.get('/routes');
  final items = routes['items'] as List<dynamic>;
  final route = items
      .cast<Map<String, dynamic>>()
      .firstWhere((r) => r['code'] == routeCode);
  final station = (route['stations'] as List<dynamic>).first as Map<String, dynamic>;
  final created = await passenger.post(
    '/passenger/requests',
    body: {'passengers_count': 1, 'pickup_station_id': station['id']},
  );
  return (created['request'] as Map<String, dynamic>)['id'] as String;
}

/// A 1x1 PNG, enough to prove the upload path end to end.
const _png = [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];

void main() {
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  test('driver signs in and the home carries the real dashboard', () async {
    final driver = await _signedIn('driver1@wasalni.local');
    final repo = DriverApiRepository(driver);
    final home = await repo.home();

    expect(home.isOnline, isA<bool>());
    expect(home.totalTrips, greaterThanOrEqualTo(0));
    expect(home.tripsToday, greaterThanOrEqualTo(0));
    expect(home.passengersToday, greaterThanOrEqualTo(0));
    expect(home.unreadNotifications, greaterThanOrEqualTo(0));
    if (home.rating != null) expect(home.rating, isA<double>());
    if (home.currentTrip != null) {
      expect(home.currentTrip!.routeCode, isNotEmpty);
      expect(home.currentTrip!.plate, isNotEmpty);
      expect(home.currentTrip!.seatsTotal, greaterThan(0));
    }
  });

  test('a waiting passenger reaches the driver, and accepting takes the ride', () async {
    final driver = await _signedIn('driver1@wasalni.local');
    final repo = DriverApiRepository(driver);
    final before = await repo.home();
    final routeCode = before.currentTrip?.routeCode ?? 'R1';

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final passenger = await _newPassenger(
      'راكب للسائق',
      'driverflow$stamp@example.com',
      '0111${stamp.toString().substring(stamp.toString().length - 7)}',
    );
    final requestId = await _newPassengerRequest(passenger, routeCode);

    final withRequest = await repo.home();
    final mine = withRequest.incomingRequests.where((r) => r.id == requestId);
    expect(mine, hasLength(1), reason: 'the driver sees the passenger who is waiting');
    final request = mine.first;
    expect(request.passengerName, isNotEmpty);
    expect(request.pickupLabel, isNotEmpty);
    expect(request.passengersCount, 1);

    await repo.answerRequest(requestId, accept: true);
    final after = await repo.home();
    expect(after.currentTrip, isNotNull, reason: 'accepting puts the driver on a trip');
    expect(after.incomingRequests.where((r) => r.id == requestId), isEmpty);

    await passenger.post('/passenger/requests/$requestId/cancel');
  });

  test('past rides come back with the route and the riders who were on them', () async {
    final driver = await _signedIn('driver1@wasalni.local');
    final rides = await DriverApiRepository(driver).pastRides();
    expect(rides, isNotEmpty, reason: 'the seeded driver has finished trips');
    // The newest finished trip may be one nobody had booked yet (a driver can
    // start and finish a trip alone), so the rider check is made on a trip that
    // actually carried someone.
    final ride = rides.first;
    expect(ride.routeName, isNotEmpty);
    expect(ride.seatsTotal, greaterThan(0));
    expect(ride.startedAt, isNotNull);
    final withRiders = rides.where((r) => r.riders.isNotEmpty);
    expect(withRiders, isNotEmpty, reason: 'a finished trip carries its riders');
    expect(withRiders.first.riders.first.name, isNotEmpty);
  });

  test('notifications come back from the API and can be marked read', () async {
    final driver = await _signedIn('driver1@wasalni.local');
    final repo = DriverApiRepository(driver);
    final items = await repo.notifications();
    expect(items, isNotEmpty, reason: 'the seeded driver has notifications');
    expect(items.first.title, isNotEmpty);
    expect(items.first.type, isNotEmpty);

    final unread = items.where((n) => !n.read).toList();
    if (unread.isNotEmpty) {
      await repo.markRead(unread.first.id);
      final after = await repo.notifications();
      expect(
        after.firstWhere((n) => n.id == unread.first.id).read,
        isTrue,
        reason: 'marking one read sticks on the server',
      );
    }
  });

  test('a new driver uploads documents and the application reaches review', () async {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final api = ApiClient(baseUrl: _baseUrl);
    final source = AuthApiRemoteDataSource(api);
    await source.register(
      name: 'سائق جديد',
      email: 'newdriver$stamp@example.com',
      password: 'Driver!2026',
      phone: '0113${stamp.toString().substring(stamp.toString().length - 7)}',
    );

    Future<String> upload() => source.uploadDocument(
      filename: 'doc$stamp.png',
      mimeType: 'image/png',
      bytes: _png,
    );

    final urls = <String>[for (var i = 0; i < 5; i++) await upload()];
    expect(urls.every((url) => url.startsWith('http')), isTrue,
        reason: 'the server returns a readable url for each document');

    await source.submitApplication(
      nationalIdFront: urls[0],
      nationalIdBack: urls[1],
      licenseFront: urls[2],
      licenseBack: urls[3],
      photo: urls[4],
    );

    final application = await api.get('/driver/application');
    final status = (application['application'] as Map<String, dynamic>?)?['status'];
    expect(status, isNotNull);
    expect(status, isNot('approved'), reason: 'a fresh application waits for review');
  });

  test('the route stations come back with coordinates for the map', () async {
    final driver = await _signedIn('driver1@wasalni.local');
    final repo = DriverApiRepository(driver);
    final home = await repo.home();
    final routeId = home.currentTrip?.routeId;
    expect(routeId, isNotNull, reason: 'the driver is on a trip with a route');

    final stations = await repo.routeStations(routeId!);
    expect(stations, isNotEmpty);
    expect(stations.first.name, isNotEmpty);
    expect(stations.first.lat, isNot(0));
    expect(stations.first.lng, isNot(0));
  });

  test('a driver sends a message and reads it back in the thread', () async {
    final driver = await _signedIn('driver1@wasalni.local');
    final repo = DriverApiRepository(driver);
    final threads = await repo.threads();
    expect(threads, isNotEmpty, reason: 'an accepted ride opens a thread');
    final thread = threads.first;
    expect(thread.otherName, isNotEmpty);

    final sent = await repo.sendMessage(thread.id, 'أنا في الطريق');
    expect(sent.body, 'أنا في الطريق');
    expect(sent.mine, isTrue);

    final messages = await repo.threadMessages(thread.id);
    expect(messages.map((m) => m.body), contains('أنا في الطريق'));
  });

  test('declining leaves the ride with the passenger', () async {
    final driver = await _signedIn('driver1@wasalni.local');
    final repo = DriverApiRepository(driver);
    final before = await repo.home();
    final routeCode = before.currentTrip?.routeCode ?? 'R1';

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final passenger = await _newPassenger(
      'راكب مرفوض',
      'driverdecline$stamp@example.com',
      '0112${stamp.toString().substring(stamp.toString().length - 7)}',
    );
    final requestId = await _newPassengerRequest(passenger, routeCode);

    await repo.answerRequest(requestId, accept: false);
    final after = await repo.home();
    expect(after.incomingRequests.where((r) => r.id == requestId), isEmpty);
    // A declined request is already closed by the server; there is nothing to cancel.
  });

  test('verification: a fresh driver can ask for a code, and a wrong code is refused', () async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final api = ApiClient(baseUrl: _baseUrl);
    final auth = AuthApiRemoteDataSource(api);
    final email = 'driver$stamp@example.com';
    await auth.register(
      name: 'سائق جديد',
      email: email,
      password: 'Driver!2026',
      phone: '012${stamp.toString().substring(stamp.toString().length - 8)}',
    );

    await auth.resendCode(email);

    await expectLater(
      auth.verifyEmail(email: email, code: '000000'),
      throwsA(isA<ApiException>()),
    );
  });
}
