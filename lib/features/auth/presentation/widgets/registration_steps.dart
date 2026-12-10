import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class RegistrationSteps extends StatelessWidget {
  const RegistrationSteps({super.key, required this.currentStep});
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    const labels = [
      '\u0627\u0644\u0628\u064a\u0627\u0646\u0627\u062a \u0627\u0644\u0623\u0633\u0627\u0633\u064a\u0629',
      '\u0627\u0644\u0645\u0633\u062a\u0646\u062f\u0627\u062a',
      '\u0645\u0631\u0627\u062c\u0639\u0629 \u0627\u0644\u0628\u064a\u0627\u0646\u0627\u062a',
    ];
    return Row(
      children: List.generate(3, (index) {
        final done = index < currentStep;
        final active = index == currentStep;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: done || active
                          ? AppColors.primary
                          : const Color(0xFFB7B1AA),
                      child: Icon(
                        done ? Icons.check : Icons.circle,
                        size: done ? 17 : 7,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      labels[index],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: active || done
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: active || done
                            ? AppColors.primary
                            : AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              if (index < 2)
                Expanded(
                  child: Container(
                    height: 2,
                    color: index < currentStep
                        ? AppColors.primary
                        : const Color(0xFFD9D0C7),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
