import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    elevation: 0,
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: AppColors.border),
    ),
    child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 3,
      ),
      leading: Container(
        width: 42,
        height: 42,
        decoration: const BoxDecoration(
          color: Color(0xFFFFE8D3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
      subtitle: Text(
        subtitle ?? _defaultSubtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
      ),
      trailing:
          trailing ??
          const Icon(Icons.chevron_left_rounded, color: AppColors.mutedText),
    ),
  );

  String get _defaultSubtitle => switch (icon) {
    Icons.person_outline_rounded => 'View and edit your personal data',
    Icons.chat_bubble_outline_rounded => 'Contact support and administration',
    Icons.history_rounded => 'View your completed rides',
    Icons.info_outline_rounded => 'Learn more about the app',
    Icons.notifications_none_rounded => 'Follow your latest notifications',
    Icons.home_outlined => 'Back to the home screen',
    Icons.dark_mode_outlined => 'Theme appearance',
    Icons.language_rounded => 'Application language',
    Icons.logout_rounded => 'Sign out from your account',
    _ => '',
  };
}
