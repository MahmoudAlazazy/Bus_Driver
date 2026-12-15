import '../../domain/entities/driver_home.dart';
import '../../domain/entities/route_station.dart';

/// What the home screen has to draw, and whether an action is in flight.
class HomeState {
  const HomeState({
    this.home,
    this.loading = true,
    this.error,
    this.busyRequestId,
    this.togglingOnline = false,
    this.stations = const [],
  });

  final DriverHome? home;
  final bool loading;
  final String? error;
  final String? busyRequestId;
  final bool togglingOnline;

  /// The stations of the route the driver is running, in order.
  final List<RouteStation> stations;

  bool get isOnline => home?.isOnline ?? false;
  bool get hasRequests => (home?.incomingRequests ?? const []).isNotEmpty;

  HomeState copyWith({
    DriverHome? home,
    bool? loading,
    String? error,
    String? busyRequestId,
    bool? togglingOnline,
    List<RouteStation>? stations,
    bool clearError = false,
    bool clearBusy = false,
  }) => HomeState(
    home: home ?? this.home,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    busyRequestId: clearBusy ? null : (busyRequestId ?? this.busyRequestId),
    togglingOnline: togglingOnline ?? this.togglingOnline,
    stations: stations ?? this.stations,
  );
}
