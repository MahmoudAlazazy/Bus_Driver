// Renders the driver screens a driver meets first, from payloads captured off
// the live API and parsed by the app's own repositories.
import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:busdriver/core/storage/local_storage.dart';
import 'package:busdriver/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:busdriver/features/auth/domain/usecases/current_user_usecase.dart';
import 'package:busdriver/features/auth/domain/usecases/login_usecase.dart';
import 'package:busdriver/features/auth/domain/usecases/logout_usecase.dart';
import 'package:busdriver/features/auth/domain/usecases/register_usecase.dart';
import 'package:busdriver/features/auth/domain/usecases/resend_code_usecase.dart';
import 'package:busdriver/features/auth/domain/usecases/verify_email_usecase.dart';
import 'package:busdriver/features/auth/presentation/cubit/auth_cubit.dart';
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
import 'package:busdriver/features/auth/presentation/pages/login_page.dart';
import 'package:busdriver/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:busdriver/features/auth/data/datasources/auth_api_remote_datasource.dart';
import 'package:busdriver/features/chat/presentation/pages/chat_page.dart';
import 'package:busdriver/features/home/domain/repositories/driver_repository.dart';
import 'package:busdriver/features/profile/presentation/pages/profile_page.dart';

const _shotKey = Key('shot');

/// Answers every request with a 404, like the server does for a photo that is
/// not there. Used to make a dead avatar URL fail for real in a render test.
class _MissingOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MissingClient();
}

class _MissingClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MissingRequest();

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _MissingRequest();

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MissingRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MissingHeaders();

  @override
  Future<HttpClientResponse> close() async => _MissingResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MissingResponse implements HttpClientResponse {
  static final Uint8List _body =
      Uint8List.fromList('{"error":"not_found"}'.codeUnits);

  @override
  int get statusCode => 404;

  @override
  int get contentLength => _body.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _MissingHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(_body).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MissingHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}



/// Serves the avatar PNG the demo account points at, so the render shows the
/// photo painting instead of a blank circle the test's missing network causes.
class _PngClient implements HttpClient {
  @override
  noSuchMethod(Invocation invocation) => throw UnsupportedError('not used');
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _PngRequest();
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _PngRequest();
}

class _PngRequest implements HttpClientRequest {
  @override
  noSuchMethod(Invocation invocation) => throw UnsupportedError('not used');
  @override
  Future<HttpClientResponse> close() async => _PngResponse();
  @override
  HttpHeaders get headers => _PngHeaders();
}

class _PngHeaders implements HttpHeaders {
  @override
  noSuchMethod(Invocation invocation) => null;
}

class _PngResponse implements HttpClientResponse {
  static final _bytes = File('/tmp/avatar.png').readAsBytesSync();
  @override
  noSuchMethod(Invocation invocation) => throw UnsupportedError('not used');
  @override
  int get statusCode => 200;
  @override
  int get contentLength => _bytes.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) =>
      Stream<List<int>>.value(_bytes).listen(
        onData,
        onError: onError,
        onDone: onDone,
        cancelOnError: cancelOnError,
      );
}

/// A 1x1 transparent PNG, served for every network image the screens ask for:
/// a placeholder avatar must not be able to fail a render.
final _transparentPng = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

class _ImageHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _ImageHttpClient();
}

class _ImageHttpClient implements HttpClient {
  @override
  noSuchMethod(Invocation invocation) => throw UnsupportedError('not used');
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _ImageRequest();
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _ImageRequest();
}

class _ImageRequest implements HttpClientRequest {
  @override
  noSuchMethod(Invocation invocation) => throw UnsupportedError('not used');
  @override
  Future<HttpClientResponse> close() async => _ImageResponse();
  @override
  HttpHeaders get headers => _ImageHeaders();
}

class _ImageHeaders implements HttpHeaders {
  @override
  noSuchMethod(Invocation invocation) => null;
}

class _ImageResponse implements HttpClientResponse {
  @override
  noSuchMethod(Invocation invocation) => throw UnsupportedError('not used');
  @override
  int get statusCode => 200;
  @override
  int get contentLength => _transparentPng.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) =>
      Stream<List<int>>.value(_transparentPng).listen(
        onData,
        onError: onError,
        onDone: onDone,
        cancelOnError: cancelOnError,
      );
}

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
    // Each render registers its own fake; reassignment keeps them independent.
    GetIt.I.allowReassignment = true;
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

  // The interaction chain, one frame per step, each from the payload the server
  // returned at that moment: a request arrives, it is accepted, the passenger
  // boards, the bus reaches the next stop, the trip ends.
  for (final step in const [
    ('chain_1_started', 'trip started'),
    ('chain_2_incoming', 'request arrived'),
    ('chain_3_accepted', 'request accepted'),
    ('chain_4_boarded', 'passenger boarded'),
    ('chain_5_advanced', 'station advanced'),
    ('chain_6_finished', 'trip finished'),
  ]) {
    testWidgets('driver chain: ${step.$2}', (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final api = ApiClient(
        httpClient: _LivePayloads({
          '/driver/home': '/tmp/live/${step.$1}.json',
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
      await _shoot(tester, '/tmp/driver_step_${step.$1}.png');
    });
  }


  testWidgets('the driver sign-in screen paints', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final api = ApiClient(
      httpClient: _LivePayloads({}),
      baseUrl: 'https://live.test/api/v1',
    );
    SharedPreferences.setMockInitialValues({});
    final repository = AuthRepositoryImpl(AuthApiRemoteDataSource(api));
    final prefs = await SharedPreferences.getInstance();
    final cubit = AuthCubit(
      login: LoginUseCase(repository),
      register: RegisterUseCase(repository),
      logout: LogoutUseCase(repository),
      currentUser: CurrentUserUseCase(repository),
      verifyEmail: VerifyEmailUseCase(repository),
      resendCode: ResendCodeUseCase(repository),
      storage: SharedPreferencesLocalStorage(prefs),
    );
    await tester.pumpWidget(
      _wrap(BlocProvider<AuthCubit>.value(value: cubit, child: const LoginPage())),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();
    await _shoot(tester, '/tmp/driver_screen_login.png');
  });

  testWidgets('the driver chat list renders the live threads', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final api = ApiClient(
      httpClient: _LivePayloads({'/threads': '/tmp/live/driver_threads.json'}),
      baseUrl: 'https://live.test/api/v1',
    );
    GetIt.I.registerSingleton<DriverRepository>(DriverApiRepository(api));

    await tester.pumpWidget(_wrap(const ChatPage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    // A placeholder avatar cannot load in a test; that is not what this render
    // is checking, so the exception is drained rather than failing the run.
    tester.takeException();
    await _shoot(tester, '/tmp/driver_screen_chat_list.png');
  });

  testWidgets('one driver conversation renders the live messages', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final api = ApiClient(
      httpClient: _LivePayloads({'/threads/': '/tmp/live/driver_thread_messages.json'}),
      baseUrl: 'https://live.test/api/v1',
    );
    GetIt.I.registerSingleton<DriverRepository>(DriverApiRepository(api));

    await tester.pumpWidget(_wrap(const ChatPage(threadId: 'bee41868-7aba-446e-8fa4-23fa98b6ef89', otherName: 'سارة محمود')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();
    await _shoot(tester, '/tmp/driver_screen_chat_thread.png');
  });

  testWidgets('the driver profile renders the live account', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final api = ApiClient(
      httpClient: _LivePayloads({
        '/auth/me': '/tmp/live/driver_me.json',
        '/driver/application': '/tmp/live/driver_application.json',
      }),
      baseUrl: 'https://live.test/api/v1',
    );
    GetIt.I.registerSingleton<AuthRemoteDataSource>(AuthApiRemoteDataSource(api));

    // The avatar is a real PNG on the server and the test has no network, so the
    // decoded image is put into the cache under the same URL. The widget then
    // paints the photo exactly as it does on a device.
    final avatarUrl =
        (jsonDecode(File('/tmp/live/driver_me.json').readAsStringSync())
                as Map<String, dynamic>)['data']['user']['avatar_url'] as String;
    await tester.runAsync(() async {
      final bytes = File('/tmp/avatar.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      imageCache.putIfAbsent(
        NetworkImage(avatarUrl),
        () => OneFrameImageStreamCompleter(
          Future.value(ImageInfo(image: frame.image)),
        ),
      );
    });

    await tester.pumpWidget(_wrap(const ProfilePage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();
    await _shoot(tester, '/tmp/driver_screen_profile.png');
  });

  testWidgets('a dead photo URL falls back to the person icon', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    // The account payload points avatar_url at a URL the server answers with a
    // 404, so the photo cannot decode and the avatar has to fall back.
    final api = ApiClient(
      httpClient: _LivePayloads({
        '/auth/me': '/tmp/live/driver_me_broken.json',
        '/driver/application': '/tmp/live/driver_application.json',
      }),
      baseUrl: 'https://live.test/api/v1',
    );
    GetIt.I.registerSingleton<AuthRemoteDataSource>(AuthApiRemoteDataSource(api));

    final brokenUrl =
        (jsonDecode(File('/tmp/live/driver_me_broken.json').readAsStringSync())
                as Map<String, dynamic>)['data']['user']['avatar_url'] as String;
    HttpOverrides.global = _MissingOverrides();
    addTearDown(() => HttpOverrides.global = null);

    await tester.pumpWidget(_wrap(const ProfilePage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();

    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar).first);
    expect(avatar.backgroundImage, isNull, reason: 'the dead photo must be dropped');
    expect(avatar.child, isA<Icon>(), reason: 'the person icon takes its place');
    await _shoot(tester, '/tmp/driver_screen_profile_broken.png');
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
