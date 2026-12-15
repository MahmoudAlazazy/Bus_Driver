import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../auth/data/datasources/auth_remote_datasource.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _darkMode = false;
  bool _arabic = true;

  String _name = 'مستخدم';
  String? _phone;
  String? _imageUrl;

  /// True once the photo URL failed to load. A broken photo then looks exactly
  /// like no photo: the same person icon, nothing new invented.
  bool _avatarBroken = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  /// The driver's own account comes from the API, so the profile shows the
  /// name and number the server has rather than whatever was typed last.
  Future<void> _loadUser() async {
    try {
      final user = await GetIt.I<AuthRemoteDataSource>().currentUser();
      if (!mounted) return;
      setState(() {
        if (user.name.trim().isNotEmpty) _name = user.name.trim();
        if (user.phone.trim().isNotEmpty) _phone = user.phone.trim();
        if ((user.avatarUrl ?? '').isNotEmpty) _imageUrl = user.avatarUrl;
      });
    } catch (_) {
      // Signed out or offline: the header keeps the stored label.
      final storage = GetIt.I<LocalStorage>();
      final name = storage.getString('user_name');
      if (!mounted) return;
      setState(() {
        if (name != null && name.trim().isNotEmpty) _name = name.trim();
        _phone = storage.getString('user_phone') ?? _phone;
      });
    }
  }

  Future<void> _logout() async {
    try {
      // Signing out on the server drops the token; the local flag follows.
      await GetIt.I<AuthRemoteDataSource>().logout();
    } catch (_) {
      // Navigation should still complete if the server is unreachable.
    }
    try {
      await GetIt.I<LocalStorage>().setBool('is_signed_in', false);
    } catch (_) {
      // Navigation should still complete if local storage is unavailable.
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Widget _switch(bool value, ValueChanged<bool> onChanged) => Switch(
    value: value,
    activeThumbColor: AppColors.primary,
    activeTrackColor: AppColors.primary.withValues(alpha: .35),
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final panelTop = topInset + 250;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          children: [
            // ───────── Header ─────────
            Container(
              height: panelTop + 40,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
              ),
            ),
            _HeaderDecor(panelTop: panelTop, topInset: topInset),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 18),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 42,
                          backgroundColor: AppColors.background,
                          // CircleAvatar asserts that an error handler comes
                          // with an image, so both switch off together.
                          onBackgroundImageError: _imageUrl == null || _avatarBroken
                              ? null
                              : (_, _) {
                                  if (!mounted) return;
                                  setState(() => _avatarBroken = true);
                                },
                          backgroundImage: _imageUrl == null || _avatarBroken
                              ? null
                              : NetworkImage(_imageUrl!),
                          child: _imageUrl == null || _avatarBroken
                              ? const Icon(
                                  Icons.person_rounded,
                                  size: 46,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          _name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (_phone != null) ...[
                        const SizedBox(height: 4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            _phone!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // ───────── White panel ─────────
            Positioned(
              top: panelTop,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(40),
                  ),
                  child: ListView(
                    // Room under the last row for the floating bar, so no tile
                    // can end up hidden behind it.
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      22,
                      26,
                      22,
                      24 + 82,
                    ),
                    children: [
                      const _SectionTitle('حسابي'),
                      const SizedBox(height: 12),
                      _MenuTile(
                        icon: Icons.person_outline_rounded,
                        title: 'بياناتي',
                        onTap: () =>
                            Navigator.pushNamed(context, '/profile-data'),
                      ),
                      _MenuTile(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'الشات',
                        onTap: () => Navigator.pushNamed(context, '/chat'),
                      ),
                      _MenuTile(
                        icon: Icons.history_rounded,
                        title: 'الرحلات السابقة',
                        onTap: () =>
                            Navigator.pushNamed(context, '/past-rides'),
                      ),
                      _MenuTile(
                        icon: Icons.info_outline_rounded,
                        title: 'عن التطبيق',
                        onTap: () => Navigator.pushNamed(context, '/about'),
                      ),
                      _MenuTile(
                        icon: Icons.notifications_none_rounded,
                        title: 'الإشعارات',
                        onTap: () =>
                            Navigator.pushNamed(context, '/notifications'),
                      ),
                      _MenuTile(
                        icon: Icons.home_outlined,
                        title: 'الرئيسية',
                        onTap: () => Navigator.pushNamed(context, '/home'),
                      ),
                      const SizedBox(height: 14),
                      const _SectionTitle('الإعدادات'),
                      const SizedBox(height: 12),
                      _MenuTile(
                        icon: Icons.dark_mode_outlined,
                        title: 'الوضع الداكن',
                        trailing: _switch(
                          _darkMode,
                          (value) => setState(() => _darkMode = value),
                        ),
                      ),
                      _MenuTile(
                        icon: Icons.language_rounded,
                        title: 'اللغة',
                        trailing: _switch(
                          _arabic,
                          (value) => setState(() => _arabic = value),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _MenuTile(
                        icon: Icons.logout_rounded,
                        title: 'تسجيل الخروج',
                        onTap: _logout,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 3),
      ),
    );
  }
}

// ═════════════════════════ Shared-style widgets ═════════════════════════

class _HeaderDecor extends StatelessWidget {
  const _HeaderDecor({required this.panelTop, required this.topInset});
  final double panelTop;
  final double topInset;

  Widget _dot(double left, double top, double size, double alpha) => Positioned(
    left: left,
    top: top,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    ),
  );

  Widget _blob(double? left, double? right, double top, double size) =>
      Positioned(
        left: left,
        right: right,
        top: top,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: .06),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      children: [
        _blob(-70, null, panelTop - 110, 210),
        _blob(null, -80, panelTop - 90, 190),
        _dot(24, topInset + 14, 4, .75),
        _dot(55, topInset + 30, 4, .65),
        _dot(82, topInset + 40, 5, .75),
        _dot(41, topInset + 58, 5, .7),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: AppColors.text,
      fontSize: 18,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
    this.color,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// لون مخصص (للّوج آوت). الافتراضي: ألوان الثيم.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.primary;
    final titleColor = color ?? AppColors.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 14, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accent, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                trailing ??
                    Icon(
                      Icons.chevron_left_rounded,
                      color: color ?? AppColors.mutedText,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
