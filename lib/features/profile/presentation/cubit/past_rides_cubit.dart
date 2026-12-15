import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/past_ride.dart';
import '../../domain/usecases/load_past_rides.dart';

/// The finished trips, as the server has them.
final class PastRidesCubit extends Cubit<PastRidesState> {
  PastRidesCubit(this._load) : super(const PastRidesState());

  final LoadPastRides _load;

  Future<void> load() async {
    emit(const PastRidesState(loading: true));
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(PastRidesState(error: failure.message)),
      (rides) => emit(PastRidesState(rides: rides)),
    );
  }
}

class PastRidesState {
  const PastRidesState({this.rides = const [], this.loading = false, this.error});

  final List<PastRide> rides;
  final bool loading;
  final String? error;
}
