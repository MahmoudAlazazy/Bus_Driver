import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, this.icon = Icons.directions_bus_filled_rounded});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    height: 76,
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: .12),
      shape: BoxShape.circle,
    ),
    child: Icon(icon, size: 47, color: AppColors.primary),
  );
}
