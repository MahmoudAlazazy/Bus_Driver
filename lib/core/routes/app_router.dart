import 'package:flutter/material.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/verify_page.dart';
import '../../features/auth/presentation/pages/recovery_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/ride_request_details_page.dart';
import '../../features/home/presentation/pages/active_ride_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/about/presentation/pages/about_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/past_rides_page.dart';

abstract final class AppRouter {
  static Route<dynamic>? onGenerateRoute(
    RouteSettings settings,
  ) => switch (settings.name) {
    '/register' => MaterialPageRoute(builder: (_) => const RegisterPage()),
    '/verify' => MaterialPageRoute(builder: (_) => const VerifyPage()),
    '/recovery' => MaterialPageRoute(builder: (_) => const RecoveryPage()),
    '/reset-password' => MaterialPageRoute(
      builder: (_) => const ResetPasswordPage(),
    ),
    '/home' => MaterialPageRoute(builder: (_) => const HomePage()),
    '/ride-details' => MaterialPageRoute(
      builder: (_) => const RideRequestDetailsPage(),
    ),
    '/active-ride' => MaterialPageRoute(builder: (_) => const ActiveRidePage()),
    '/chat' => MaterialPageRoute(builder: (_) => const ChatPage()),
    '/notifications' => MaterialPageRoute(
      builder: (_) => const NotificationsPage(),
    ),
    '/onboarding' => MaterialPageRoute(builder: (_) => const OnboardingPage()),
    '/about' => MaterialPageRoute(builder: (_) => const AboutPage()),
    '/profile' => MaterialPageRoute(builder: (_) => const ProfilePage()),
    '/past-rides' => MaterialPageRoute(builder: (_) => const PastRidesPage()),
    '/' => MaterialPageRoute(builder: (_) => const LoginPage()),
    _ => null,
  };
}
