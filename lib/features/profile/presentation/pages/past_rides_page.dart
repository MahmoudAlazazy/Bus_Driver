import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../domain/entities/past_ride.dart';
import '../cubit/past_rides_cubit.dart';

class PastRidesPage extends StatelessWidget {
  const PastRidesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GetIt.I<PastRidesCubit>()..load(),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/إعلان الرحلات السابقة بحافلة فاخرة.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 12,
                    left: 16,
                    child: Material(
                      color: Theme.of(context).colorScheme.surface,
                      shape: const CircleBorder(),
                      elevation: 3,
                      child: IconButton(
                        tooltip: 'رجوع',
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: BlocBuilder<PastRidesCubit, PastRidesState>(
                  builder: (context, state) {
                    if (state.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.error != null) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(state.error!, textAlign: TextAlign.center),
                            TextButton(
                              onPressed: () => context.read<PastRidesCubit>().load(),
                              child: const Text('جرّب تاني'),
                            ),
                          ],
                        ),
                      );
                    }
                    if (state.rides.isEmpty) {
                      return const Center(
                        child: Text(
                          'لسه مفيش رحلات خلصت',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () => context.read<PastRidesCubit>().load(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(14, 16, 14, 20),
                        itemCount: state.rides.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, index) {
                          final ride = state.rides[index];
                          return _PastRideCard(
                            station: ride.routeName.isEmpty ? ride.routeCode : ride.routeName,
                            time: _formatTime(ride),
                            passengers: ride.riders
                                .map((r) => _Passenger(
                                      r.name,
                                      r.isStudent ? 'طالب' : 'دكتور',
                                    ))
                                .toList(),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
      ),
    ),
  );

  /// The day and time the server says the trip ran.
  static String _formatTime(PastRide ride) {
    final start = ride.startedAt?.toLocal();
    if (start == null) return 'وقت غير مسجل';
    final hour = start.hour % 12 == 0 ? 12 : start.hour % 12;
    final minute = start.minute.toString().padLeft(2, '0');
    final suffix = start.hour < 12 ? 'ص' : 'م';
    return '${start.day}/${start.month} · $hour:$minute $suffix';
  }
}

class _Passenger {
  const _Passenger(this.name, this.role);
  final String name;
  final String role;
}

class _PastRideCard extends StatefulWidget {
  const _PastRideCard({
    required this.station,
    required this.time,
    required this.passengers,
  });
  final String station;
  final String time;
  final List<_Passenger> passengers;

  @override
  State<_PastRideCard> createState() => _PastRideCardState();
}

class _PastRideCardState extends State<_PastRideCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    elevation: 2,
    shadowColor: Theme.of(context).shadowColor,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => expanded = !expanded),
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Column(
          children: [
            Row(
              textDirection: TextDirection.ltr,
              children: [
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.text,
                  size: 28,
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 15,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'مكتملة',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(width: 1, height: 52, color: AppColors.border),
                const SizedBox(width: 12),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.station,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: AppColors.mutedText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.time,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ClipPath(
                  clipper: _BusImageClipper(),
                  child: SizedBox(
                    width: 78,
                    height: 72,
                    child: Image.asset(
                      'assets/images/إعلان الرحلات السابقة بحافلة فاخرة.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ),
              ],
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 250),
              crossFadeState: expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                children: [
                  const Divider(height: 22),
                  ...widget.passengers.map(
                    (passenger) => _PassengerTile(passenger: passenger),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BusImageClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(18, 0)
      ..lineTo(size.width - 16, 0)
      ..quadraticBezierTo(size.width, 0, size.width, 16)
      ..lineTo(size.width, size.height - 16)
      ..quadraticBezierTo(size.width, size.height, size.width - 16, size.height)
      ..lineTo(18, size.height)
      ..quadraticBezierTo(5, size.height, 8, size.height - 12)
      ..lineTo(18, 10)
      ..quadraticBezierTo(20, 0, 18, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _PassengerTile extends StatelessWidget {
  const _PassengerTile({required this.passenger});
  final _Passenger passenger;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.avatarBackground,
          backgroundImage: AssetImage(
            passenger.role == '\u062f\u0643\u062a\u0648\u0631'
                ? AppAssets.doctor
                : AppAssets.student,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            passenger.name,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.tagBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                passenger.role == 'دكتور'
                    ? Icons.school_outlined
                    : Icons.school_rounded,
                size: 15,
              ),
              const SizedBox(width: 4),
              Text(
                passenger.role,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
