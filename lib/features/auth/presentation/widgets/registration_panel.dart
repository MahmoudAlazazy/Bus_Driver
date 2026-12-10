import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class RegistrationPanel extends StatelessWidget {
  const RegistrationPanel({
    super.key,
    required this.child,
    required this.title,
    required this.icon,
  });
  final Widget child;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFCF8),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: const Color(0xFFEEDFD2)),
    ),
    child: Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 38),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}
