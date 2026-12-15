import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../../../shared/widgets/ride_map.dart';
import '../widgets/ride_request_card.dart';
import '../widgets/route_stations.dart';
import '../../domain/entities/driver_home.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'ride_request_details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GetIt.I<HomeCubit>()..load(),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              final home = state.home;
              final trip = home?.currentTrip;
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: RouteStations(
                          stations: [
                            for (final station in state.stations) station.name,
                          ],
                        ),
                      ),
                      const _NotificationButton(),
                    ],
                  ),
                  _MapSection(
                    driver: home != null && home.hasLocation
                        ? LatLng(home.lat!, home.lng!)
                        : null,
                    stations: [
                      for (final station in state.stations)
                        LatLng(station.lat, station.lng),
                    ],
                  ),
                  _DutyBar(state: state),
                  if (trip != null) _TripBanner(trip: trip),
                  const _RequestsHeader(),
                  Expanded(child: _body(context, state)),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 0),
      ),
    ),
  );

  Widget _body(BuildContext context, HomeState state) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final requests = state.home?.incomingRequests ?? const [];
    if (requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<HomeCubit>().load(),
        child: ListView(
          children: [
            const SizedBox(height: 60),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 44,
                    color: AppColors.text.withValues(alpha: .4),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    state.error ?? 'مفيش طلبات رحلات دلوقتي',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  if (state.error != null)
                    TextButton(
                      onPressed: () => context.read<HomeCubit>().load(),
                      child: const Text('جرّب تاني'),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<HomeCubit>().load(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 20),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          return _RequestTile(
            request: request,
            busy: state.busyRequestId == request.id,
          );
        },
      ),
    );
  }
}

/// One waiting passenger, with the two answers a driver can give.
class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.request, required this.busy});

  final IncomingRequest request;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    return Column(
      children: [
        RideRequestCard(
          name: request.passengerName.isEmpty ? 'راكب' : request.passengerName,
          location: request.pickupLabel.isEmpty ? 'محطة غير محددة' : request.pickupLabel,
          passengers: request.passengersCount,
          minutes: request.minutesAgo,
          avatarColor: const Color(0xFFB7C2D2),
          onTap: () => Navigator.pushNamed(
            context,
            '/ride-details',
            arguments: {
              'name': request.passengerName,
              'location': request.pickupLabel,
              'passengers': request.passengersCount,
              'minutes': request.minutesAgo,
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: busy ? null : () => cubit.answer(request.id, accept: true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: const StadiumBorder(),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('قبول', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : () => cubit.answer(request.id, accept: false),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                  child: const Text('رفض', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// On duty or off duty, and the numbers for today.
class _DutyBar extends StatelessWidget {
  const _DutyBar({required this.state});
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final home = state.home;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              home == null
                  ? 'بنحمّل حالة الحساب'
                  : 'رحلات النهارده ${home.tripsToday} · ${home.passengersToday} راكب'
                        '${home.rating == null ? '' : ' · تقييمك ${home.rating!.toStringAsFixed(1)}'}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text),
            ),
          ),
          Switch(
            value: state.isOnline,
            onChanged: state.togglingOnline
                ? null
                : (_) => context.read<HomeCubit>().toggleOnline(),
          ),
        ],
      ),
    );
  }
}

/// The trip the driver is running now, with the one action left on it.
class _TripBanner extends StatelessWidget {
  const _TripBanner({required this.trip});
  final DriverTrip trip;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final running = trip.status == 'active';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.routeName.isEmpty ? trip.routeCode : trip.routeName,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
                Text(
                  '${trip.plate} · ${trip.seatsTaken}/${trip.seatsTotal} راكب',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: running ? cubit.completeCurrentTrip : cubit.startCurrentTrip,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: const StadiumBorder(),
            ),
            child: Text(
              running ? 'إنهاء الرحلة' : 'بدء الرحلة',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationButton extends StatefulWidget {
  const _NotificationButton();

  @override
  State<_NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends State<_NotificationButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 14, right: 2),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final progress = _controller.value;
            final bounce = math.sin(progress * math.pi);
            final shake = math.sin(progress * math.pi * 6);

            return Transform.translate(
              offset: Offset(0, -4 * bounce),
              child: Transform.scale(
                scale: 1 + (0.08 * bounce),
                child: Transform.rotate(angle: 0.12 * shake, child: child),
              ),
            );
          },
          child: IconButton(
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
            tooltip: 'الإشعارات',
            style: IconButton.styleFrom(
              side: const BorderSide(color: AppColors.border, width: 1.2),
              shape: const CircleBorder(),
              backgroundColor: Colors.white,
            ),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.text,
              size: 29,
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            child: const Text(
              '3',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MapSection extends StatelessWidget {
  const _MapSection({this.driver, this.stations = const []});

  final LatLng? driver;
  final List<LatLng> stations;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SafeArea(
                child: RideMap(
                  isActive: false,
                  driver: driver,
                  route: stations,
                  stations: stations,
                ),
              ),
            ),
          ),
        ),
      );
    },
    child: Container(
      height: 320,
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
          bottom: Radius.circular(26),
        ),
      ),
      child: RideMap(
        isActive: false,
        driver: driver,
        route: stations,
        stations: stations,
      ),
    ),
  );
}

class _RequestsHeader extends StatelessWidget {
  const _RequestsHeader();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(22, 18, 22, 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '\u0627\u0644\u0637\u0644\u0628\u0627\u062a \u0627\u0644\u0648\u0627\u0631\u062f\u0629',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_rounded, color: AppColors.mutedText),
            SizedBox(width: 5),
            Text(
              '\u0631\u0643\u0627\u0628 7',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.mutedText,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
