import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/widgets/auth_background.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: AuthBackground(
        overlayOpacity: .08,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _header(context)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _brandCard(),
                    const SizedBox(height: 16),
                    _sectionTitle(
                      '\u0639\u0646 \u062a\u0637\u0628\u064a\u0642 \u0648\u0637\u0646\u064a',
                    ),
                    _aboutCard(),
                    const SizedBox(height: 16),
                    _sectionTitle(
                      '\u0645\u0645\u064a\u0632\u0627\u062a\u0646\u0627',
                    ),
                    _featuresCard(),
                    const SizedBox(height: 16),
                    _sectionTitle(
                      '\u0627\u0644\u0645\u0633\u0627\u0639\u062f\u0629 \u0648\u0627\u0644\u0645\u0639\u0644\u0648\u0645\u0627\u062a',
                    ),
                    _linksCard(context),
                    const SizedBox(height: 22),
                    const Center(
                      child: Text(
                        '\u0648\u0637\u0646\u064a \u2022 \u0645\u0639\u0643 \u0641\u064a \u0643\u0644 \u0631\u062d\u0644\u0629',
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Center(
                      child: Text(
                        '\u0627\u0644\u0625\u0635\u062f\u0627\u0631 1.0.0',
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 18, 12),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_forward_ios_rounded),
        ),
        const Expanded(
          child: Text(
            '\u0639\u0646 \u0627\u0644\u062a\u0637\u0628\u064a\u0642',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(width: 48),
      ],
    ),
  );

  Widget _brandCard() => Container(
    padding: const EdgeInsets.all(18),
    decoration: _decoration(),
    child: Row(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: .12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.directions_bus_filled_rounded,
            color: AppColors.primary,
            size: 42,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '\u0648\u0637\u0646\u064a',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 4),
              Text(
                '\u062a\u0637\u0628\u064a\u0642 \u0625\u062f\u0627\u0631\u0629 \u0631\u062d\u0644\u0627\u062a \u0627\u0644\u0633\u0627\u0626\u0642\u064a\u0646',
                style: TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
    ),
  );

  Widget _aboutCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: _decoration(),
    child: const Text(
      '\u0648\u0637\u0646\u064a \u0647\u0648 \u062d\u0644\u0643 \u0627\u0644\u0630\u0643\u064a \u0644\u0625\u062f\u0627\u0631\u0629 \u0631\u062d\u0644\u0627\u062a\u0643 \u0648\u0645\u062a\u0627\u0628\u0639\u0629 \u0637\u0644\u0628\u0627\u062a \u0627\u0644\u0631\u0643\u0648\u0628 \u0628\u0633\u0647\u0648\u0644\u0629 \u0648\u0623\u0645\u0627\u0646. \u0646\u0633\u0627\u0639\u062f\u0643 \u0639\u0644\u0649 \u062a\u0646\u0638\u064a\u0645 \u0648\u0631\u062f\u064a\u0627\u062a\u0643 \u0648\u0627\u0644\u0648\u0635\u0648\u0644 \u0644\u0644\u0631\u0643\u0627\u0628 \u0641\u064a \u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0646\u0627\u0633\u0628.',
      style: TextStyle(
        color: AppColors.mutedText,
        fontSize: 14,
        height: 1.7,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _featuresCard() => Container(
    padding: const EdgeInsets.symmetric(vertical: 6),
    decoration: _decoration(),
    child: Column(
      children: [
        _feature(
          Icons.calendar_month_rounded,
          '\u0625\u062f\u0627\u0631\u0629 \u0648\u0631\u062f\u064a\u0627\u062a\u0643',
          '\u0646\u0638\u0645 \u0645\u0648\u0627\u0639\u064a\u062f \u0631\u062d\u0644\u0627\u062a\u0643 \u0628\u0633\u0647\u0648\u0644\u0629',
        ),
        _feature(
          Icons.route_rounded,
          '\u0645\u062a\u0627\u0628\u0639\u0629 \u0627\u0644\u0631\u062d\u0644\u0627\u062a',
          '\u062a\u0627\u0628\u0639 \u0645\u0633\u0627\u0631 \u0627\u0644\u0631\u062d\u0644\u0629 \u0641\u064a \u0627\u0644\u0648\u0642\u062a \u0627\u0644\u062d\u0642\u064a\u0642\u064a',
        ),
        _feature(
          Icons.security_rounded,
          '\u0623\u0645\u0627\u0646 \u0648\u062e\u0635\u0648\u0635\u064a\u0629',
          '\u0628\u064a\u0627\u0646\u0627\u062a\u0643 \u0645\u062d\u0645\u064a\u0629 \u062f\u0627\u0626\u0645\u0627',
        ),
      ],
    ),
  );

  Widget _feature(IconData icon, String title, String subtitle) => ListTile(
    leading: CircleAvatar(
      backgroundColor: const Color(0xFFFFE4C5),
      child: Icon(icon, color: AppColors.primary, size: 21),
    ),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
    ),
  );

  Widget _linksCard(BuildContext context) => Container(
    decoration: _decoration(),
    child: Column(
      children: [
        _link(
          Icons.support_agent_rounded,
          '\u062a\u0648\u0627\u0635\u0644 \u0645\u0639 \u0627\u0644\u062f\u0639\u0645',
          () => Navigator.pushNamed(context, '/chat'),
        ),
        _link(
          Icons.privacy_tip_outlined,
          '\u0633\u064a\u0627\u0633\u0629 \u0627\u0644\u062e\u0635\u0648\u0635\u064a\u0629',
          () {},
        ),
        _link(
          Icons.description_outlined,
          '\u0627\u0644\u0634\u0631\u0648\u0637 \u0648\u0627\u0644\u0623\u062d\u0643\u0627\u0645',
          () {},
        ),
      ],
    ),
  );

  Widget _link(IconData icon, String title, VoidCallback onTap) => ListTile(
    onTap: onTap,
    leading: Icon(icon, color: AppColors.primary),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
    trailing: const Icon(
      Icons.arrow_back_ios_rounded,
      size: 16,
      color: AppColors.mutedText,
    ),
  );

  BoxDecoration _decoration() => BoxDecoration(
    color: const Color(0xF7FFFCF8),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: AppColors.border),
    boxShadow: const [
      BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
    ],
  );
}
