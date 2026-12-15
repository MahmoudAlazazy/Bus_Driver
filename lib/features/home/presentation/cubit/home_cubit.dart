import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/answer_ride_request.dart';
import '../../domain/usecases/complete_trip.dart';
import '../../domain/usecases/load_driver_home.dart';
import '../../domain/usecases/set_driver_online.dart';
import '../../domain/usecases/start_trip.dart';
import 'home_state.dart';

/// Holds the driver's dashboard: it reads the API and never invents a request,
/// a trip or a number that the server did not send.
final class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required LoadDriverHome loadHome,
    required SetDriverOnline setOnline,
    required AnswerRideRequest answer,
    required StartTrip startTrip,
    required CompleteTrip completeTrip,
  }) : _loadHome = loadHome,
       _setOnline = setOnline,
       _answer = answer,
       _startTrip = startTrip,
       _completeTrip = completeTrip,
       super(const HomeState());

  final LoadDriverHome _loadHome;
  final SetDriverOnline _setOnline;
  final AnswerRideRequest _answer;
  final StartTrip _startTrip;
  final CompleteTrip _completeTrip;

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(state.copyWith(loading: true, clearError: true));
    final result = await _loadHome(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(loading: false, error: failure.message)),
      (home) => emit(HomeState(home: home, loading: false)),
    );
  }

  Future<void> toggleOnline() async {
    if (state.togglingOnline) return;
    emit(state.copyWith(togglingOnline: true, clearError: true));
    final result = await _setOnline(!state.isOnline);
    await result.fold(
      (failure) async => emit(state.copyWith(error: failure.message)),
      (_) => load(silent: true),
    );
    emit(state.copyWith(togglingOnline: false));
  }

  Future<void> answer(String requestId, {required bool accept}) async {
    emit(state.copyWith(busyRequestId: requestId, clearError: true));
    final result = await _answer(
      AnswerRideRequestParams(requestId: requestId, accept: accept),
    );
    await result.fold(
      (failure) async => emit(state.copyWith(error: failure.message)),
      (_) => load(silent: true),
    );
    emit(state.copyWith(clearBusy: true));
  }

  Future<void> startCurrentTrip() async {
    final tripId = state.home?.currentTrip?.id;
    if (tripId == null) return;
    final result = await _startTrip(tripId);
    await result.fold(
      (failure) async => emit(state.copyWith(error: failure.message)),
      (_) => load(silent: true),
    );
  }

  Future<void> completeCurrentTrip() async {
    final tripId = state.home?.currentTrip?.id;
    if (tripId == null) return;
    final result = await _completeTrip(tripId);
    await result.fold(
      (failure) async => emit(state.copyWith(error: failure.message)),
      (_) => load(silent: true),
    );
  }
}
