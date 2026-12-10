import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class RequestSummaryCard extends StatelessWidget {
  const RequestSummaryCard({super.key, required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 20),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8EF),
      borderRadius: BorderRadius.circular(19),
      boxShadow: const [
        BoxShadow(
          color: Color(0x18000000),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      children: [
        const Icon(
          Icons.directions_bus_filled_rounded,
          color: AppColors.primary,
          size: 73,
        ),
        const SizedBox(width: 12),
        Container(
          height: 62,
          width: 1,
          color: AppColors.primary.withValues(alpha: .35),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 31,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                '\u0637\u0644\u0628\u0627\u062a \u0631\u0643\u0648\u0628 \u062c\u062f\u064a\u062f\u0629',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        const Icon(Icons.groups_rounded, color: AppColors.primary, size: 43),
      ],
    ),
  );
}
