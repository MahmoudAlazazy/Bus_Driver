import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_colors.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _resolveEntryPoint();
  }

  Future<void> _resolveEntryPoint() async {
    final preferences = await SharedPreferences.getInstance();
    final firstRun = preferences.getBool('has_seen_onboarding') != true;
    final signedIn = preferences.getBool('is_signed_in') == true;
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      firstRun
          ? '/onboarding'
          : signedIn
          ? '/home'
          : '/',
    );
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppColors.background,
    body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
  );
}
