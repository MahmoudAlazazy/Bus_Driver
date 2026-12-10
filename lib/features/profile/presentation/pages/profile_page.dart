import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_tile.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _darkMode = false;
  bool _arabic = true;

  void _logout() {
    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'الملف الشخصي',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 28),
          children: [
            const ProfileHeader(),
            const SizedBox(height: 26),
            const Text(
              'حسابي',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            ProfileMenuTile(
              icon: Icons.person_outline_rounded,
              title: 'بياناتي',
              onTap: () => Navigator.pushNamed(context, '/register'),
            ),
            ProfileMenuTile(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'الشات',
              onTap: () => Navigator.pushNamed(context, '/chat'),
            ),
            ProfileMenuTile(
              icon: Icons.history_rounded,
              title: 'الرحلات السابقة',
              onTap: () => Navigator.pushNamed(context, '/past-rides'),
            ),
            ProfileMenuTile(
              icon: Icons.info_outline_rounded,
              title: 'عن التطبيق',
              onTap: () => Navigator.pushNamed(context, '/about'),
            ),
            ProfileMenuTile(
              icon: Icons.notifications_none_rounded,
              title: 'الإشعارات',
              onTap: () => Navigator.pushNamed(context, '/notifications'),
            ),
            ProfileMenuTile(
              icon: Icons.home_outlined,
              title: 'الرئيسية',
              onTap: () => Navigator.pushNamed(context, '/home'),
            ),
            const SizedBox(height: 8),
            const Text(
              'الإعدادات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            ProfileMenuTile(
              icon: Icons.dark_mode_outlined,
              title: 'الوضع الداكن',
              trailing: Switch(
                value: _darkMode,
                activeThumbColor: AppColors.primary,
                onChanged: (value) => setState(() => _darkMode = value),
              ),
            ),
            ProfileMenuTile(
              icon: Icons.language_rounded,
              title: 'اللغة',
              trailing: Switch(
                value: _arabic,
                activeThumbColor: AppColors.primary,
                onChanged: (value) => setState(() => _arabic = value),
              ),
            ),
            const SizedBox(height: 12),
            ProfileMenuTile(
              icon: Icons.logout_rounded,
              title: 'تسجيل الخروج',
              onTap: _logout,
              trailing: const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 4),
    ),
  );
}
