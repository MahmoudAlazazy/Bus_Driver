import 'package:flutter/material.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/verify_page.dart';
import '../../features/auth/presentation/pages/recovery_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/ride_request_details_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/about/presentation/pages/about_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/past_rides_page.dart';
import '../../features/profile/presentation/pages/profile_data_page.dart';

abstract final class AppRouter {
  static Route<dynamic>? onGenerateRoute(
    RouteSettings settings,
  ) => switch (settings.name) {
    '/login' => MaterialPageRoute(builder: (_) => const LoginPage()),
    '/register' => MaterialPageRoute(builder: (_) => const RegisterPage()),
    '/verify' => MaterialPageRoute(builder: (_) => const VerifyPage()),
    '/recovery' => MaterialPageRoute(builder: (_) => const RecoveryPage()),
    '/reset-password' => MaterialPageRoute(
      builder: (_) => const ResetPasswordPage(),
    ),
    '/home' => MaterialPageRoute(builder: (_) => const HomePage()),
    '/ride-details' => MaterialPageRoute(
      builder: (_) => const RideRequestDetailsPage(
        name: '\u0623\u062d\u0645\u062f \u0645\u062d\u0645\u062f \u0639\u0644\u064a',
        location: '\u0627\u0644\u0645\u062f\u064a\u0646\u0629 \u0627\u0644\u062c\u0627\u0645\u0639\u064a\u0629 - \u0623\u0645\u0627\u0645 \u0645\u0628\u0646\u0649 B1',
        passengers: 1,
        minutes: 2,
        avatarColor: Color(0xFFB7C2D2),
      ),
    ),
    '/chat' => MaterialPageRoute(builder: (_) => const ChatPage()),
    '/notifications' => MaterialPageRoute(
      builder: (_) => const NotificationsPage(),
    ),
    '/onboarding' => MaterialPageRoute(builder: (_) => const OnboardingPage()),
    '/about' => MaterialPageRoute(builder: (_) => const AboutPage()),
    '/profile' => MaterialPageRoute(builder: (_) => const ProfilePage()),
    '/profile-data' => MaterialPageRoute(
      builder: (_) => const ProfileDataPage(),
    ),
    '/past-rides' => MaterialPageRoute(builder: (_) => const PastRidesPage()),
    '/' => MaterialPageRoute(builder: (_) => const LoginPage()),
    _ => null,
  };
}
