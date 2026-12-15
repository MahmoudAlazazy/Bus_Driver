// Renders the driver home with the position stream stopped, so the state the
// driver sees when his location is off can be looked at instead of assumed.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:geolocator/geolocator.dart';

import 'package:busdriver/core/network/api_client.dart';
import 'package:busdriver/core/storage/local_storage.dart';
import 'package:busdriver/core/theme/app_theme.dart';
import 'package:busdriver/features/home/data/driver_location_service.dart';
import 'package:busdriver/features/home/data/location_gate.dart';
import 'package:busdriver/features/home/domain/entities/driver_home.dart';
import 'package:busdriver/features/home/domain/repositories/driver_repository.dart';
import 'package:busdriver/features/home/domain/usecases/answer_ride_request.dart';
import 'package:busdriver/features/home/domain/usecases/complete_trip.dart';
import 'package:busdriver/features/home/domain/usecases/load_driver_home.dart';
import 'package:busdriver/features/home/domain/usecases/set_driver_online.dart';
import 'package:busdriver/features/home/domain/usecases/start_trip.dart';
import 'package:busdriver/features/home/presentation/cubit/home_cubit.dart';
import 'package:busdriver/features/home/presentation/pages/home_page.dart';
import 'package:busdriver/shared/widgets/ride_map.dart';

import 'visual_home_test.dart'
    show FakeHomeRepository, loadFont, latinFont, arabicFont;

const _shotKey = Key('shot');

class _Session extends ApiClient {
  @override
  bool get isSignedIn => true;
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

/// A phone where the driver said no to location.
class _DeniedGate implements LocationGate {
  @override
  Future<bool> serviceEnabled() async => true;
  @override
  Future<LocationPermission> check() async => LocationPermission.denied;
  @override
  Future<LocationPermission> request() async => LocationPermission.denied;
  @override
  Future<bool> openAppSettings() async => true;
  @override
  Future<bool> openLocationSettings() async => true;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFont(latinFont, const [
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf',
    ]);
    await loadFont(arabicFont, const [
      '/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf',
      '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
    ]);
    await loadFont('MaterialIcons', const [
      '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  testWidgets('the home screen says the location is off, without changing its design',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    RideMap.loadTiles = false;
    final repository = FakeHomeRepository();
    final cubit = HomeCubit(
      repository: repository,
      loadHome: LoadDriverHome(repository),
      setOnline: SetDriverOnline(repository),
      answer: AnswerRideRequest(repository),
      startTrip: StartTrip(repository),
      completeTrip: CompleteTrip(repository),
    );
    final service = DriverLocationService(
      repository: repository,
      api: _Session(),
      storage: _Memory(),
      gate: _DeniedGate(),
      fixes: const Stream.empty(),
      retryEvery: const Duration(hours: 1),
    );
    GetIt.I.registerSingleton<DriverLocationService>(service);
    addTearDown(() {
      service.detach();
      GetIt.I.reset();
    });
    service.attach();

    final base = AppTheme.light;
    await tester.pumpWidget(
      RepaintBoundary(
        key: _shotKey,
        child: MaterialApp(
          theme: base.copyWith(
            textTheme: base.textTheme.apply(
              fontFamily: latinFont,
              fontFamilyFallback: const [arabicFont],
            ),
          ),
          home: HomePage(cubit: cubit),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('اللوكيشن مقفول'), findsWidgets);
    expect(find.text('اسمح باللوكيشن'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);

    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('/tmp/driver_home_location_off.png').writeAsBytesSync(data!.buffer.asUint8List());
      image.dispose();
    });

    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
  });
}
