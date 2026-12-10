import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/widgets/auth_background.dart';
import '../../../../shared/widgets/ride_map.dart';

class ActiveRidePage extends StatelessWidget {
  const ActiveRidePage({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: AuthBackground(
        overlayOpacity: .12,
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(child: RideMap(isActive: true)),
              PositionedDirectional(top: 12, start: 16, child: _back(context)),
              PositionedDirectional(
                top: 12,
                end: 16,
                child: _callButton(context),
              ),
              PositionedDirectional(
                top: 12,
                start: 72,
                end: 72,
                child: _title(),
              ),
              PositionedDirectional(
                top: 92,
                start: 10,
                end: 10,
                child: _tripStats(),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: _destinationSheet(),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _map() => Stack(
    children: [
      Positioned.fill(
        child: Image.asset(
          'assets/images/auth_background.png',
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
      Positioned.fill(child: ColoredBox(color: Color(0x553F4F5C))),
      Center(
        child: Icon(
          Icons.navigation_rounded,
          color: AppColors.primary,
          size: 110,
        ),
      ),
      const PositionedDirectional(
        top: 205,
        end: 75,
        child: Icon(
          Icons.location_on_rounded,
          color: AppColors.primary,
          size: 56,
        ),
      ),
      const PositionedDirectional(
        bottom: 230,
        start: 135,
        child: Icon(
          Icons.directions_bus_filled_rounded,
          color: AppColors.primary,
          size: 54,
        ),
      ),
      PositionedDirectional(start: 15, bottom: 245, child: _zoomControls()),
      PositionedDirectional(
        end: 15,
        bottom: 250,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 4,
          child: IconButton(
            onPressed: () {},
            tooltip: 'My location',
            icon: const Icon(Icons.my_location_rounded, size: 28),
          ),
        ),
      ),
    ],
  );

  Widget _back(BuildContext context) => Material(
    color: Colors.white,
    shape: const CircleBorder(),
    elevation: 3,
    child: IconButton(
      onPressed: () => Navigator.pop(context),
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back_ios_new_rounded),
    ),
  );

  Widget _callButton(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    elevation: 3,
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.pushNamed(context, '/chat'),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.text,
              size: 18,
            ),
            SizedBox(width: 7),
            Text(
              '\u0645\u062d\u0627\u062f\u062b\u0629',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _title() => const Column(
    children: [
      Text(
        '\u0627\u0644\u0631\u062d\u0644\u0629 \u0627\u0644\u062d\u0627\u0644\u064a\u0629  •',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
      ),
      Text(
        '\u0627\u062a\u062c\u0647 \u0625\u0644\u0649 \u0645\u0648\u0642\u0639 \u0627\u0644\u0631\u0643\u0627\u0628',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ],
  );

  Widget _tripStats() => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xF7FFFCF8),
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 10)],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _stat(
          Icons.groups_rounded,
          '1',
          '\u0639\u062f\u062f \u0627\u0644\u0631\u0643\u0627\u0628',
        ),
        _stat(
          Icons.access_time_filled_rounded,
          '12 \u062f\u0642\u064a\u0642\u0629',
          '\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u062a\u0628\u0642\u064a',
        ),
        _stat(
          Icons.route_rounded,
          '3.8 \u0643\u0645',
          '\u0627\u0644\u0645\u0633\u0627\u0641\u0629 \u0627\u0644\u062a\u0642\u0631\u064a\u0628\u064a\u0629',
        ),
      ],
    ),
  );

  Widget _stat(IconData icon, String value, String label) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 21, color: AppColors.text),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  Widget _zoomControls() => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    elevation: 3,
    child: Column(
      children: [
        IconButton(
          onPressed: () {},
          tooltip: 'Zoom in',
          icon: const Icon(Icons.add_rounded),
        ),
        Container(width: 25, height: 1, color: AppColors.border),
        IconButton(
          onPressed: () {},
          tooltip: 'Zoom out',
          icon: const Icon(Icons.remove_rounded),
        ),
      ],
    ),
  );

  Widget _destinationSheet() => Container(
    margin: const EdgeInsets.fromLTRB(6, 0, 6, 8),
    padding: const EdgeInsets.fromLTRB(14, 16, 14, 15),
    decoration: const BoxDecoration(
      color: Color(0xFFFFFCF8),
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(35),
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
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE4C5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: AppColors.primary,
                size: 31,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\u0634\u0627\u0631\u0639 \u0627\u0644\u062c\u0627\u0645\u0639\u0629 \u0627\u0644\u0631\u0626\u064a\u0633\u064a',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    '\u0623\u0645\u0627\u0645 \u0643\u0644\u064a\u0629 \u0627\u0644\u0647\u0646\u062f\u0633\u0629',
                    style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                  ),
                ],
              ),
            ),
            const CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFFB7C2D2),
              child: Icon(Icons.person_rounded, color: Colors.white, size: 38),
            ),
          ],
        ),
        const Divider(height: 22),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.warning_amber_rounded),
                label: const Text(
                  '\u0628\u0644\u0627\u063a \u0639\u0646 \u0645\u0634\u0643\u0644\u0629',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text(
                  '\u062a\u0645 \u0627\u0644\u0648\u0635\u0648\u0644',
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
}
