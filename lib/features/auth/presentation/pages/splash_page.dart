import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../onboarding/presentation/pages/onboarding_page.dart';
import 'login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveEntryPoint();
    });
  }

  Future<void> _resolveEntryPoint() async {
    Widget destination = const LoginPage();

    try {
      final storage = GetIt.I<LocalStorage>();
      final firstRun = storage.getBool('has_seen_onboarding') != true;
      final signedIn = storage.getBool('is_signed_in') == true;
      destination = firstRun
          ? const OnboardingPage()
          : signedIn
          ? const HomePage()
          : const LoginPage();
    } catch (_) {
      // If local storage is unavailable, let the user continue to login.
      destination = const LoginPage();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppColors.background,
    body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
  );
}
