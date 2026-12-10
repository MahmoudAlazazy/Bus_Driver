import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class RouteStations extends StatelessWidget {
  const RouteStations({super.key});

  static const stations = [
    'البوابة الرئيسية',
    'كلية الهندسة',
    'ميدان الجزيرة',
    'محطة الدقي',
    'مدينة نصر',
  ];

  @override
  Widget build(BuildContext context) => Container(
    height: 58,
    margin: const EdgeInsets.symmetric(horizontal: 18),
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 7)],
    ),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: stations.length,
        separatorBuilder: (_, _) => const _RouteSeparator(),
        itemBuilder: (_, index) => _StationItem(name: stations[index]),
      ),
    ),
  );
}

class _StationItem extends StatelessWidget {
  const _StationItem({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.mutedText,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 5),
        const Icon(
          Icons.location_on_outlined,
          color: AppColors.primary,
          size: 17,
        ),
      ],
    ),
  );
}

class _RouteSeparator extends StatelessWidget {
  const _RouteSeparator();
  @override
  Widget build(BuildContext context) => const Center(
    child: Icon(
      Icons.chevron_left_rounded,
      size: 17,
      color: AppColors.mutedText,
    ),
  );
}
