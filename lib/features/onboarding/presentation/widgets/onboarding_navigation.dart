import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class OnboardingNavigation extends StatelessWidget {
  const OnboardingNavigation({
    super.key,
    required this.current,
    required this.total,
    required this.onNext,
    required this.isLast,
  });
  final int current;
  final int total;
  final VoidCallback onNext;
  final bool isLast;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Container(
      height: 78,
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: const Color(0xFFE7E0D8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(27),
            ),
            child: Text(
              '${current + 1} / $total',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: _progress()),
          const SizedBox(width: 14),
          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: onNext,
              icon: const Icon(Icons.arrow_forward_rounded, size: 21),
              label: Text(
                isLast
                    ? '\u0627\u0628\u062f\u0623 \u0627\u0644\u0622\u0646'
                    : '\u0627\u0644\u062a\u0627\u0644\u064a',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                side: const BorderSide(color: Color(0xFFFFB07B), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _progress() => Row(
    children: List.generate(total, (index) {
      final active = index <= current;
      return Expanded(
        child: Row(
          children: [
            if (index > 0)
              Expanded(
                child: Container(
                  height: 3,
                  color: index <= current
                      ? AppColors.primary
                      : const Color(0xFFD8D1CA),
                ),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: active && index == current ? 34 : 16,
              height: 16,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: active ? AppColors.primary : const Color(0xFFBEB7B0),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
      );
    }),
  );
}
