// Renders the past rides and notifications screens with the device font stack
// and writes the pixels to /tmp so the layout can be looked at.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:busdriver/core/theme/app_theme.dart';
import 'package:busdriver/features/chat/domain/entities/chat_thread.dart';
import 'package:busdriver/features/home/domain/entities/driver_home.dart';
import 'package:busdriver/features/home/domain/entities/route_station.dart';
import 'package:busdriver/features/home/domain/repositories/driver_repository.dart';
import 'package:busdriver/features/notifications/domain/entities/driver_notification.dart';
import 'package:busdriver/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:busdriver/features/notifications/presentation/pages/notifications_page.dart';
import 'package:busdriver/features/profile/domain/entities/past_ride.dart';
import 'package:busdriver/features/profile/domain/usecases/load_past_rides.dart';
import 'package:busdriver/features/profile/presentation/cubit/past_rides_cubit.dart';
import 'package:busdriver/features/profile/presentation/pages/past_rides_page.dart';

const _shotKey = Key('shot');
const _latin = 'Roboto';
const _arabic = 'NotoSansArabic';

class _FakeRepository implements DriverRepository {
  @override
  Future<List<PastRide>> pastRides({int page = 1}) async => [
    PastRide(
      id: 'trip-1',
      routeName: 'خط الجامعة',
      routeCode: 'R1',
      seatsTaken: 3,
      seatsTotal: 14,
      startedAt: DateTime(2026, 12, 13, 23, 23),
      endedAt: DateTime(2026, 12, 14, 0, 23),
      riders: const [
        PastRider(name: 'سارة محمود', pickupLabel: 'كلية الهندسة', isStudent: true),
        PastRider(name: 'محمد خالد', pickupLabel: 'المدينة الجامعية', isStudent: true),
      ],
    ),
  ];

  @override
  Future<List<DriverNotification>> notifications() async => [
    DriverNotification(
      id: 'n1',
      title: 'طلب رحلة جديد',
      body: 'راكب مستني عند البوابة الرئيسية',
      type: 'ride_request',
      read: false,
      minutesAgo: 2,
    ),
    DriverNotification(
      id: 'n2',
      title: 'تم تأكيد الرحلة',
      body: 'الراكب أكد الحجز على خط الجامعة',
      type: 'request_accepted',
      read: false,
      minutesAgo: 15,
    ),
  ];

  @override
  Future<DriverHome> home() async => const DriverHome(
    isOnline: true,
    tripsToday: 0,
    passengersToday: 0,
    unreadNotifications: 2,
    totalTrips: 42,
  );

  @override
  Future<List<RouteStation>> routeStations(String routeId) async => const [];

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

Widget _app(Widget child) {
  final base = AppTheme.light;
  return MaterialApp(
    theme: base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: _latin,
        fontFamilyFallback: const [_arabic],
      ),
    ),
    home: RepaintBoundary(key: _shotKey, child: child),
  );
}

Future<void> _capture(WidgetTester tester, String path) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  late _FakeRepository repository;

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
  });

  setUp(() {
    repository = _FakeRepository();
    GetIt.I
      ..registerSingleton<DriverRepository>(repository)
      ..registerFactory(() => PastRidesCubit(LoadPastRides(repository)))
      ..registerFactory(() => NotificationsCubit(repository));
  });

  tearDown(() => GetIt.I.reset());

  testWidgets('past rides show the real trip and its riders', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const PastRidesPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('خط الجامعة'), findsOneWidget);
    expect(find.text('سارة محمود'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _capture(tester, '/tmp/driver_past_rides.png');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('notifications show the real feed', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const NotificationsPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('طلب رحلة جديد'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _capture(tester, '/tmp/driver_notifications.png');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
