import 'package:get_it/get_it.dart';

import '../../features/home/data/driver_location_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_api_remote_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/home/data/repositories/driver_api_repository.dart';
import '../../features/home/domain/repositories/driver_repository.dart';
import '../../features/home/domain/usecases/answer_ride_request.dart';
import '../../features/home/domain/usecases/complete_trip.dart';
import '../../features/home/domain/usecases/load_driver_home.dart';
import '../../features/home/domain/usecases/set_driver_online.dart';
import '../../features/home/domain/usecases/start_trip.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/profile/domain/usecases/load_past_rides.dart';
import '../../features/profile/presentation/cubit/past_rides_cubit.dart';
import '../network/api_client.dart';
import '../platform/location_platform.dart';
import '../storage/local_storage.dart';
import '../../features/auth/domain/usecases/resend_code_usecase.dart';
import '../../features/auth/domain/usecases/verify_email_usecase.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  final preferences = await SharedPreferences.getInstance();

  final api = ApiClient(prefs: preferences);
  await api.restore();

  sl
    ..registerSingleton<ApiClient>(api)
    ..registerLazySingleton<LocalStorage>(
      () => SharedPreferencesLocalStorage(preferences),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthApiRemoteDataSource(sl()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => RegisterUseCase(sl()))
    ..registerLazySingleton(() => LogoutUseCase(sl()))
    ..registerLazySingleton(() => CurrentUserUseCase(sl()))
    ..registerLazySingleton(() => VerifyEmailUseCase(sl()))
    ..registerLazySingleton(() => ResendCodeUseCase(sl()))
    ..registerLazySingleton<DriverRepository>(() => DriverApiRepository(sl()))
    ..registerLazySingleton<LocationPlatform>(() => const LocationPlatform())
    ..registerLazySingleton<DriverLocationService>(
      () => DriverLocationService(repository: sl(), api: sl(), storage: sl(), platform: sl()),
    )
    ..registerFactory(
      () => HomeCubit(
        repository: sl(),
        loadHome: LoadDriverHome(sl()),
        setOnline: SetDriverOnline(sl()),
        answer: AnswerRideRequest(sl()),
        startTrip: StartTrip(sl()),
        completeTrip: CompleteTrip(sl()),
      ),
    )
    ..registerFactory(() => PastRidesCubit(LoadPastRides(sl())))
    ..registerFactory(() => NotificationsCubit(sl()));
}
