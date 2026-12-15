import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_assets.dart';

class RideRequestCard extends StatelessWidget {
  const RideRequestCard({
    super.key,
    required this.name,
    required this.location,
    required this.passengers,
    required this.minutes,
    required this.avatarColor,
    this.role = 'طالب',
    this.onTap,
    this.onAccept,
    this.onDecline,
  });
  final String name;
  final String location;
  final int passengers;
  final int minutes;
  final Color avatarColor;
  final String role;
  final VoidCallback? onTap;

  /// The two answers the driver can give; the buttons stay inert without them.
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF7),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 31,
            backgroundColor: avatarColor,
            backgroundImage: AssetImage(
              role == '\u062f\u0643\u062a\u0648\u0631'
                  ? AppAssets.doctor
                  : AppAssets.student,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFC487),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              role == 'دكتور'
                                  ? Icons.school_outlined
                                  : Icons.school_rounded,
                              size: 15,
                              color: AppColors.text,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              role,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
                        size: 17,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          location,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.groups_rounded,
                        color: AppColors.primary,
                        size: 17,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '\u0639\u062f\u062f \u0627\u0644\u0631\u0643\u0627\u0628: $passengers',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 1,
            height: 90,
            color: AppColors.primary.withValues(alpha: .25),
          ),
          Column(
            children: [
              _actionButton(
                label: '\u0642\u0628\u0648\u0644',
                icon: Icons.check_rounded,
                filled: true,
                onPressed: onAccept,
              ),
              const SizedBox(height: 7),
              _actionButton(
                label: '\u0631\u0641\u0636',
                icon: Icons.close_rounded,
                filled: false,
                onPressed: onDecline,
              ),
              const SizedBox(height: 6),
              Text(
                '$minutes \u062f\u0642\u0627\u0626\u0642',
                style: const TextStyle(fontSize: 10, color: AppColors.text),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _actionButton({
    required String label,
    required IconData icon,
    required bool filled,
    required VoidCallback? onPressed,
  }) => SizedBox(
    width: 91,
    height: 31,
    child: OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: filled ? AppColors.primary : Colors.transparent,
        foregroundColor: filled ? Colors.white : AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
  );
}
