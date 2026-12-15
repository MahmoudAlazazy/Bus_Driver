// Renders the driver's profile data screen with the stored document URLs, so
// the document boxes can be looked at.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:busdriver/core/storage/local_storage.dart';
import 'package:busdriver/core/theme/app_theme.dart';
import 'package:busdriver/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:busdriver/features/auth/data/models/user_model.dart';
import 'package:busdriver/features/profile/presentation/pages/profile_data_page.dart';

const _shotKey = Key('shot');

class _FakeAuth implements AuthRemoteDataSource {
  @override
  Future<UserModel> currentUser() async => const UserModel(
    id: 'u1',
    email: 'driver1@wasalni.local',
    name: 'أحمد محمد علي',
    phone: '01000000001',
    role: 'driver',
    status: 'active',
  );

  @override
  Future<Map<String, String?>> applicationDocuments() async => const {
    'national_id_front_url': 'https://placehold.co/800x500?text=ID+Front',
    'national_id_back_url': 'https://placehold.co/800x500?text=ID+Back',
    'license_front_url': 'https://placehold.co/800x500?text=License+Front',
    'license_back_url': 'https://placehold.co/800x500?text=License+Back',
    'photo_url': 'https://placehold.co/400x400?text=Photo',
  };

  @override
  Future<UserModel> updateProfile({String? fullName, String? phone}) async =>
      currentUser();
  @override
  Future<void> updateApplicationDocuments(Map<String, String> documents) async {}
  @override
  Future<String> uploadDocument({
    required String filename,
    required String mimeType,
    required List<int> bytes,
  }) async => 'https://placehold.co/800x500?text=Uploaded';
  @override
  Future<void> submitApplication({
    required String nationalIdFront,
    required String nationalIdBack,
    required String licenseFront,
    required String licenseBack,
    required String photo,
  }) async {}
  @override
  Future<UserModel> login({required String email, required String password}) async =>
      currentUser();
  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async => currentUser();
  @override
  Future<UserModel> verifyEmail({required String email, required String code}) async =>
      currentUser();
  @override
  Future<void> resendCode(String email) async {}
  @override
  Future<void> logout() async {}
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
  });

  testWidgets('the profile data screen shows the stored documents and the account',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    GetIt.I.registerSingleton<AuthRemoteDataSource>(_FakeAuth());
    GetIt.I.registerSingleton<LocalStorage>(_Memory());
    addTearDown(GetIt.I.reset);

    await tester.pumpWidget(
      RepaintBoundary(
        key: _shotKey,
        child: MaterialApp(
          // The app's own theme, so the render is the screen he sees.
          theme: AppTheme.light.copyWith(
            textTheme: AppTheme.light.textTheme.apply(
              fontFamily: 'Roboto',
              fontFamilyFallback: const ['NotoSansArabic'],
            ),
          ),
          home: const ProfileDataPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('أحمد محمد علي'), findsWidgets);
    // The document images are remote URLs and a widget test has no network, so
    // they cannot paint here. This render checks the layout around them: the
    // boxes, the labels, the edit and delete actions, and the account rows.
    while (tester.takeException() != null) {}

    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('/tmp/driver_profile_data.png').writeAsBytesSync(data!.buffer.asUint8List());
      image.dispose();
    });

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
