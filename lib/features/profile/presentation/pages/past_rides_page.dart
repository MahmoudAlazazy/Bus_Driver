import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';

class PastRidesPage extends StatelessWidget {
  const PastRidesPage({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text(
          'الرحلات السابقة',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) => Card(
          elevation: 0,
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFE8D3),
              child: Icon(
                Icons.directions_bus_rounded,
                color: AppColors.primary,
              ),
            ),
            title: Text(
              index.isEven ? 'شارع الجامعة الرئيسي' : 'المدينة الجامعية',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(index.isEven ? 'اليوم، 09:45 ص' : 'أمس، 01:20 م'),
            trailing: const Text(
              'مكتملة',
              style: TextStyle(
                color: Color(0xFF239447),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
    ),
  );
}
