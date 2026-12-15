// Renders the driver screens a driver meets first, from payloads captured off
// the live API and parsed by the app's own repositories.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import 'package:busdriver/core/network/api_client.dart';
import 'package:busdriver/core/theme/app_theme.dart';
import 'package:busdriver/features/home/data/repositories/driver_api_repository.dart';
import 'package:busdriver/features/home/domain/usecases/answer_ride_request.dart';
import 'package:busdriver/features/home/domain/usecases/complete_trip.dart';
import 'package:busdriver/features/home/domain/usecases/load_driver_home.dart';
import 'package:busdriver/features/home/domain/usecases/set_driver_online.dart';
import 'package:busdriver/features/home/domain/usecases/start_trip.dart';
import 'package:busdriver/features/home/presentation/cubit/home_cubit.dart';
import 'package:busdriver/features/home/presentation/pages/home_page.dart';
import 'package:busdriver/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:busdriver/features/notifications/presentation/pages/notifications_page.dart';
import 'package:busdriver/features/profile/domain/usecases/load_past_rides.dart';
import 'package:busdriver/features/profile/presentation/cubit/past_rides_cubit.dart';
import 'package:busdriver/features/profile/presentation/pages/past_rides_page.dart';

const _shotKey = Key('shot');

class _LivePayloads extends http.BaseClient {
  _LivePayloads(this.files);
  final Map<String, String> files;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = request.url.path;
    for (final entry in files.entries) {
      if (path.contains(entry.key)) {
        final bytes = File(entry.value).readAsBytesSync();
        return http.StreamedResponse(
          Stream.value(bytes),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
    }
    return http.StreamedResponse(Stream.value(Uint8List(0)), 404);
  }
}

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    loader.addFont(
      Future.value(ByteData.view(Uint8List.fromList(file.readAsBytesSync()).buffer)),
    );
    loaded = true;
  }
  if (loaded) await loader.load();
}

Widget _wrap(Widget child) {
  // The app's own theme, so the render is the screen he sees.
  final base = AppTheme.light;
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Roboto',
        fontFamilyFallback: const ['NotoSansArabic'],
      ),
    ),
    home: RepaintBoundary(key: _shotKey, child: child),
  );
}

Future<void> _shoot(WidgetTester tester, String path) async {
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_shotKey),
    );
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFont('Roboto', const [
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf',
    ]);
    await _loadFont('NotoSansArabic', const [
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

  testWidgets('driver home renders the live duty state', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final api = ApiClient(
      httpClient: _LivePayloads({
        '/driver/home': '/tmp/live/driver_home.json',
        '/driver/trips': '/tmp/live/driver_trips.json',
      }),
      baseUrl: 'https://live.test/api/v1',
    );
    final repository = DriverApiRepository(api);
    final cubit = HomeCubit(
      repository: repository,
      loadHome: LoadDriverHome(repository),
      setOnline: SetDriverOnline(repository),
      answer: AnswerRideRequest(repository),
      startTrip: StartTrip(repository),
      completeTrip: CompleteTrip(repository),
    );

    await tester.pumpWidget(_wrap(HomePage(cubit: cubit)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    await _shoot(tester, '/tmp/driver_screen_home.png');
  });

  testWidgets('driver home shows an incoming request on a running trip', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final api = ApiClient(
      httpClient: _LivePayloads({
        '/driver/home': '/tmp/live/driver_home_request.json',
        '/routes/': '/tmp/live/route_one.json',
      }),
      baseUrl: 'https://live.test/api/v1',
    );
    final repository = DriverApiRepository(api);
    final cubit = HomeCubit(
      repository: repository,
      loadHome: LoadDriverHome(repository),
      setOnline: SetDriverOnline(repository),
      answer: AnswerRideRequest(repository),
      startTrip: StartTrip(repository),
      completeTrip: CompleteTrip(repository),
    );

    await tester.pumpWidget(_wrap(HomePage(cubit: cubit)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    await _shoot(tester, '/tmp/driver_screen_home_request.png');
  });

  testWidgets('past rides renders the live finished trips', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final api = ApiClient(
      httpClient: _LivePayloads({
        '/driver/past-rides': '/tmp/live/driver_past.json',
      }),
      baseUrl: 'https://live.test/api/v1',
    );
    final repository = DriverApiRepository(api);
    GetIt.I.registerSingleton<PastRidesCubit>(PastRidesCubit(LoadPastRides(repository)));

    await tester.pumpWidget(_wrap(const PastRidesPage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    await _shoot(tester, '/tmp/driver_screen_past_rides.png');
  });

  testWidgets('driver notifications render the live list', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final api = ApiClient(
      httpClient: _LivePayloads({
        '/notifications': '/tmp/live/driver_notifications.json',
      }),
      baseUrl: 'https://live.test/api/v1',
    );
    final repository = DriverApiRepository(api);
    GetIt.I.registerSingleton<NotificationsCubit>(NotificationsCubit(repository));

    await tester.pumpWidget(_wrap(const NotificationsPage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    await _shoot(tester, '/tmp/driver_screen_notifications.png');
  });
}
