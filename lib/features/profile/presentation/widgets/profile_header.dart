import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 116,
        height: 116,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: AppColors.primary, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/driver_avatar.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: Color(0xFFFFE7D2),
              child: Icon(Icons.person, size: 62, color: AppColors.primary),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'أحمد محمد علي',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
      ),
      const SizedBox(height: 4),
      const Text(
        'سائق رحلات',
        style: TextStyle(fontSize: 15, color: AppColors.mutedText),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFD9F5D7),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'متصل الآن',
              style: TextStyle(
                color: Color(0xFF198B2A),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.circle, size: 12, color: Color(0xFF1EB52E)),
          ],
        ),
      ),
    ],
  );
}
