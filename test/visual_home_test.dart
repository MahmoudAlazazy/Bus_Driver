// Renders the driver home at phone size with the device font stack and writes
// the pixels to /tmp, so the layout can be looked at instead of assumed.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:busdriver/core/theme/app_theme.dart';
import 'package:busdriver/features/home/data/driver_location_sender.dart';
import 'package:busdriver/features/home/domain/entities/driver_home.dart';
import 'package:busdriver/features/profile/domain/entities/past_ride.dart';
import 'package:busdriver/features/home/domain/entities/route_station.dart';
import 'package:busdriver/features/home/domain/repositories/driver_repository.dart';
import 'package:busdriver/features/home/domain/usecases/answer_ride_request.dart';
import 'package:busdriver/features/home/domain/usecases/complete_trip.dart';
import 'package:busdriver/features/home/domain/usecases/load_driver_home.dart';
import 'package:busdriver/features/home/domain/usecases/set_driver_online.dart';
import 'package:busdriver/features/home/domain/usecases/start_trip.dart';
import 'package:busdriver/features/home/presentation/cubit/home_cubit.dart';
import 'package:busdriver/features/home/presentation/pages/home_page.dart';
import 'package:busdriver/features/chat/domain/entities/chat_thread.dart';
import 'package:busdriver/features/notifications/domain/entities/driver_notification.dart';
import 'package:busdriver/shared/widgets/ride_map.dart';

const _shotKey = Key('shot');
const _latin = 'Roboto';
const _arabic = 'NotoSansArabic';

class _FakeDriverRepository implements DriverRepository {
  @override
  Future<DriverHome> home() async => const DriverHome(
    isOnline: true,
    tripsToday: 3,
    passengersToday: 11,
    unreadNotifications: 4,
    totalTrips: 42,
    rating: 4.8,
    lat: 26.5591,
    lng: 31.6948,
    currentTrip: DriverTrip(
      id: 'trip-1',
      status: 'active',
      routeId: 'route-1',
      routeName: 'خط الجامعة',
      routeCode: 'R1',
      plate: 'أ ب ج 1234',
      seatsTotal: 14,
      seatsTaken: 5,
    ),
    incomingRequests: [
      IncomingRequest(
        id: 'req-1',
        passengerName: 'سارة محمود',
        pickupLabel: 'البوابة الرئيسية',
        passengersCount: 1,
        minutesAgo: 2,
      ),
      IncomingRequest(
        id: 'req-2',
        passengerName: 'محمد خالد',
        pickupLabel: 'كلية الهندسة',
        passengersCount: 2,
        minutesAgo: 5,
      ),
    ],
  );

  @override
  Future<List<RouteStation>> routeStations(String routeId) async => const [
    RouteStation(name: 'البوابة الرئيسية', lat: 26.5591, lng: 31.6948, sequence: 1),
    RouteStation(name: 'كلية الهندسة', lat: 26.5563, lng: 31.6912, sequence: 2),
    RouteStation(name: 'ميدان الجزيرة', lat: 26.5518, lng: 31.7002, sequence: 3),
  ];

  @override
  Future<bool> setOnline(bool online) async => online;

  @override
  Future<void> pushLocation({required double lat, required double lng, double? heading, double? speedMps}) async {}

  @override
  Future<void> answerRequest(String requestId, {required bool accept}) async {}

  @override
  Future<void> startTrip(String tripId) async {}

  @override
  Future<void> completeTrip(String tripId) async {}

  @override
  Future<List<PastRide>> pastRides({int page = 1}) async => const [];

  @override
  Future<List<DriverNotification>> notifications() async => const [];

  @override
  Future<void> markRead(String notificationId) async {}

  @override
  Future<void> markAllRead() async {}

  @override
  Future<List<ChatThread>> threads() async => const [];

  @override
  Future<List<ChatMessage>> threadMessages(String threadId) async => const [];

  @override
  Future<ChatMessage> sendMessage(String threadId, String body) async =>
      const ChatMessage(id: 'm1', body: '', mine: true);

  @override
  Future<void> markThreadRead(String threadId) async {}
}

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(file.readAsBytesSync()).buffer)));
    loaded = true;
  }
  if (loaded) await loader.load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFont(_latin, const [
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf',
    ]);
    await _loadFont(_arabic, const [
      '/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf',
      '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
    ]);
    await _loadFont('MaterialIcons', const [
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => '/tmp',
        );
  });

  testWidgets('driver home renders the real dashboard', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    RideMap.loadTiles = false;
    final repository = _FakeDriverRepository();
    final cubit = HomeCubit(
      repository: repository,
      loadHome: LoadDriverHome(repository),
      setOnline: SetDriverOnline(repository),
      answer: AnswerRideRequest(repository),
      startTrip: StartTrip(repository),
      completeTrip: CompleteTrip(repository),
      locationSender: DriverLocationSender(repository: repository, fixes: const Stream<DriverFix>.empty()),
    );

    final base = AppTheme.light;
    await tester.pumpWidget(
      MaterialApp(
        theme: base.copyWith(
          textTheme: base.textTheme.apply(
            fontFamily: _latin,
            fontFamilyFallback: const [_arabic],
          ),
        ),
        home: RepaintBoundary(key: _shotKey, child: HomePage(cubit: cubit)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('سارة محمود'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('/tmp/driver_home.png').writeAsBytesSync(data!.buffer.asUint8List());
      image.dispose();
    });

    await tester.pumpWidget(const SizedBox.shrink());
    cubit.close();
  });
}
