import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class AuthBackground extends StatelessWidget {
  const AuthBackground({
    super.key,
    required this.child,
    this.overlayOpacity = .08,
  });
  final Widget child;
  final double overlayOpacity;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.background,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.background,
          AppColors.background.withValues(alpha: .94 + overlayOpacity / 10),
        ],
      ),
    ),
    child: child,
  );
}
