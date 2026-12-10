import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class RegistrationHeader extends StatelessWidget {
  const RegistrationHeader({super.key});

  @override
  Widget build(BuildContext context) => Container(
    height: 178,
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFFFE9CF), Color(0xFFFFF8EF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
    ),
    child: Stack(
      children: [
        PositionedDirectional(
          start: 22,
          top: 22,
          child: Icon(
            Icons.location_on_rounded,
            color: AppColors.primary,
            size: 42,
          ),
        ),
        PositionedDirectional(
          start: 42,
          bottom: 16,
          child: Icon(
            Icons.directions_bus_filled_rounded,
            color: AppColors.primary,
            size: 74,
          ),
        ),
        PositionedDirectional(
          end: 24,
          top: 30,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\u0648\u0637\u0646\u064a',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                ),
              ),
              Text(
                '\u0645\u0639\u0643 \u0641\u064a \u0643\u0644 \u0631\u062d\u0644\u0629',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          end: 22,
          bottom: 16,
          child: Icon(
            Icons.location_city_rounded,
            color: AppColors.primary.withValues(alpha: .3),
            size: 83,
          ),
        ),
      ],
    ),
  );
}
