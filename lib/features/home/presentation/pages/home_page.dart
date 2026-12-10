import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../../../shared/widgets/ride_map.dart';
import '../widgets/ride_request_card.dart';
import '../widgets/route_stations.dart';
import 'ride_request_details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const RouteStations(),
            const _MapSection(),
            const _RequestsHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 20),
                children: [
                  RideRequestCard(
                    name: 'أحمد محمد علي',
                    location: 'المدينة الجامعية - أمام مبنى B1',
                    passengers: 1,
                    minutes: 2,
                    avatarColor: const Color(0xFFB7C2D2),
                    onTap: () => _openDetails(
                      context,
                      name: 'أحمد محمد علي',
                      location: 'المدينة الجامعية - أمام مبنى B1',
                      passengers: 1,
                      minutes: 2,
                      avatarColor: const Color(0xFFB7C2D2),
                    ),
                  ),
                  RideRequestCard(
                    name: 'سارة محمود',
                    location: 'كلية الهندسة',
                    passengers: 2,
                    minutes: 5,
                    avatarColor: Color(0xFFD8B9AA),
                    onTap: () => _openDetails(
                      context,
                      name: 'سارة محمود',
                      location: 'كلية الهندسة',
                      passengers: 2,
                      minutes: 5,
                      avatarColor: const Color(0xFFD8B9AA),
                    ),
                  ),
                  RideRequestCard(
                    name: 'محمد خالد',
                    location: 'المدينة الجامعية',
                    passengers: 1,
                    minutes: 7,
                    avatarColor: Color(0xFFB7B0A5),
                    onTap: () => _openDetails(
                      context,
                      name: 'محمد خالد',
                      location: 'المدينة الجامعية',
                      passengers: 1,
                      minutes: 7,
                      avatarColor: const Color(0xFFB7B0A5),
                    ),
                  ),
                  RideRequestCard(
                    name: 'دنيا علي',
                    location: 'كلية العلوم',
                    passengers: 3,
                    minutes: 10,
                    avatarColor: Color(0xFFE2C8D0),
                    onTap: () => _openDetails(
                      context,
                      name: 'دنيا علي',
                      location: 'كلية العلوم',
                      passengers: 3,
                      minutes: 10,
                      avatarColor: const Color(0xFFE2C8D0),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 0),
    ),
  );
}

void _openDetails(
  BuildContext context, {
  required String name,
  required String location,
  required int passengers,
  required int minutes,
  required Color avatarColor,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => RideRequestDetailsPage(
      name: name,
      location: location,
      passengers: passengers,
      minutes: minutes,
      avatarColor: avatarColor,
    ),
  );
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
    child: Row(
      children: [
        _RoundButton(
          icon: Icons.arrow_forward_ios_rounded,
          onTap: () => Navigator.pop(context),
        ),
        const Expanded(
          child: Text(
            'اختيار الوجهة',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(width: 48),
      ],
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: const CircleBorder(),
    elevation: 2,
    child: IconButton(
      onPressed: onTap,
      icon: Icon(icon, color: AppColors.text),
    ),
  );
}

class _RouteLine extends StatelessWidget {
  const _RouteLine();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(color: Color(0x12000000), blurRadius: 7),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.alt_route_rounded, color: AppColors.primary, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'خط السير',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'موقعي الحالي  →  ميدان التحرير',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (MediaQuery.sizeOf(context).width < 0)
          TextField(
            decoration: InputDecoration(
              hintText: 'ميدان التحرير',
              suffixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.primary,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        const SizedBox(height: 10),
        if (MediaQuery.sizeOf(context).width < 0)
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _FilterChip(
                icon: Icons.star_border_rounded,
                label: 'أماكن محفوظة',
              ),
              _FilterChip(icon: Icons.access_time_rounded, label: 'أخيرة'),
              _FilterChip(icon: Icons.map_outlined, label: 'من الخريطة'),
            ],
          ),
      ],
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 5)],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.mutedText),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _MapSection extends StatelessWidget {
  const _MapSection();

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SafeArea(child: RideMap(isActive: false)),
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
      child: const RideMap(isActive: false),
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
