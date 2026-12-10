import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/widgets/auth_background.dart';
import '../../../../shared/widgets/ride_map.dart';

class RideRequestDetailsPage extends StatelessWidget {
  const RideRequestDetailsPage({
    super.key,
    this.name =
        '\u0623\u062d\u0645\u062f \u0645\u062d\u0645\u062f \u0639\u0644\u064a',
  });
  final String name;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: AuthBackground(
        overlayOpacity: .08,
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(child: RideMap(isActive: false)),
              PositionedDirectional(
                top: 18,
                start: 16,
                child: _closeButton(context),
              ),
              PositionedDirectional(
                top: 20,
                end: 16,
                child: _newRequestBadge(),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: _detailsSheet(context),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _mapPreview() => Container(
    height: double.infinity,
    decoration: const BoxDecoration(color: Color(0xFF6E7477)),
    child: Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: .52,
            child: Image.asset(
              'assets/images/auth_background.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
        Center(
          child: Icon(
            Icons.route_rounded,
            size: 120,
            color: AppColors.primary.withValues(alpha: .85),
          ),
        ),
        const PositionedDirectional(
          bottom: 270,
          start: 80,
          child: Icon(
            Icons.directions_bus_filled_rounded,
            size: 58,
            color: AppColors.primary,
          ),
        ),
        const PositionedDirectional(
          top: 105,
          end: 40,
          child: Icon(
            Icons.location_on_rounded,
            size: 60,
            color: AppColors.primary,
          ),
        ),
      ],
    ),
  );

  Widget _closeButton(BuildContext context) => Material(
    color: Colors.white,
    shape: const CircleBorder(),
    elevation: 3,
    child: IconButton(
      onPressed: () => Navigator.pop(context),
      tooltip: 'Close',
      icon: const Icon(Icons.close_rounded),
    ),
  );

  Widget _newRequestBadge() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xDD252525),
      borderRadius: BorderRadius.circular(22),
    ),
    child: const Row(
      children: [
        Text(
          '\u0637\u0644\u0628 \u062c\u062f\u064a\u062f',
          style: TextStyle(color: Colors.white, fontSize: 11),
        ),
        SizedBox(width: 7),
        Icon(
          Icons.notifications_active_rounded,
          color: AppColors.primary,
          size: 18,
        ),
      ],
    ),
  );

  Widget _detailsSheet(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(6, 0, 6, 8),
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
    decoration: const BoxDecoration(
      color: Color(0xFFFFFBF7),
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(36),
        bottom: Radius.circular(28),
      ),
      boxShadow: [
        BoxShadow(
          color: Color(0x44000000),
          blurRadius: 18,
          offset: Offset(0, -5),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 68,
          height: 5,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE3C8),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 5),
          ),
          child: const Icon(
            Icons.directions_car_filled_rounded,
            color: AppColors.primary,
            size: 34,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          '\u0637\u0644\u0628 \u0631\u062d\u0644\u0629 \u062c\u062f\u064a\u062f',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const Text(
          '\u064a\u0631\u062c\u0649 \u0645\u0631\u0627\u062c\u0639\u0629 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0631\u062d\u0644\u0629 \u0648\u0642\u0628\u0648\u0644\u0647\u0627',
          style: TextStyle(color: AppColors.mutedText),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4C5),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Row(
                children: [
                  Icon(Icons.school_rounded, size: 20),
                  SizedBox(width: 7),
                  Text(
                    '\u0637\u0627\u0644\u0628',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'أحمد محمد علي',
                textAlign: TextAlign.end,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
            ),
            const CircleAvatar(
              radius: 27,
              backgroundColor: Color(0xFFB7C2D2),
              child: Icon(Icons.person_rounded, color: Colors.white, size: 38),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _locationCard(),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _stat(
              Icons.groups_rounded,
              '\u0639\u062f\u062f \u0627\u0644\u0631\u0643\u0627\u0628',
              '\u0631\u0627\u0643\u0628 1',
            ),
            _stat(
              Icons.access_time_rounded,
              '\u0645\u0648\u0639\u062f \u0627\u0644\u0631\u062d\u0644\u0629',
              '09:45 \u0635',
            ),
            _stat(
              Icons.route_rounded,
              '\u0627\u0644\u0645\u0633\u0627\u0641\u0629 \u0627\u0644\u062a\u0642\u0631\u064a\u0628\u064a\u0629',
              '3.8 \u0643\u0645',
            ),
          ],
        ),
        const SizedBox(height: 13),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFD09E),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer_outlined, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                '00:01:45',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(width: 8),
              Text(
                '\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u062a\u0628\u0642\u064a \u0644\u0642\u0628\u0648\u0644 \u0627\u0644\u0637\u0644\u0628',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.close_rounded),
                label: const Text(
                  '\u0631\u0641\u0636 \u0627\u0644\u0637\u0644\u0628',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.text,
                  side: const BorderSide(color: AppColors.text),
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/active-ride'),
                icon: const Icon(Icons.check_rounded),
                label: const Text(
                  '\u0642\u0628\u0648\u0644 \u0627\u0644\u0637\u0644\u0628',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _locationCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF5EA),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(
              Icons.location_on_rounded,
              color: AppColors.primary,
              size: 28,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: const [
                Text(
                  '\u0627\u0644\u0645\u0648\u0642\u0639 \u0627\u0644\u062d\u0627\u0644\u064a',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '\u0627\u0644\u0645\u062f\u064a\u0646\u0629 \u0627\u0644\u062c\u0627\u0645\u0639\u064a\u0629 - \u0623\u0645\u0627\u0645 \u0645\u0628\u0646\u0649 B1',
                ),
              ],
            ),
          ],
        ),
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(Icons.flag_rounded, color: AppColors.primary, size: 27),
            const Text(
              '\u0627\u0644\u0648\u062c\u0647\u0629\n\u0628\u0648\u0627\u0628\u0629 \u0627\u0644\u062c\u0627\u0645\u0639\u0629',
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _stat(IconData icon, String label, String value) => Expanded(
    child: Column(
      children: [
        Icon(icon, color: AppColors.text, size: 24),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
        ),
      ],
    ),
  );
}
