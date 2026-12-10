import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../widgets/onboarding_navigation.dart';
import '../widgets/onboarding_page_view.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final controller = PageController();
  int index = 0;
  final pages = const [
    OnboardingPageView(
      image: 'assets/images/onboarding1.png',
      title: '\u0625\u062f\u0627\u0631\u0629 \u0627\u0644\u0648\u0631\u062f\u064a\u0627\u062a',
      description: '\u0627\u0633\u062a\u0644\u0645 \u0648\u0631\u062f\u064a\u0627\u062a\u0643 \u0628\u0633\u0647\u0648\u0644\u0629\n\u0648\u0645\u062a\u0627\u0628\u0639\u0629 \u0645\u0648\u0627\u0639\u064a\u062f\u0643',
    ),
    OnboardingPageView(
      image: 'assets/images/onboarding2.png',
      title: '\u0645\u062a\u0627\u0628\u0639\u0629 \u0627\u0644\u0631\u062d\u0644\u0627\u062a',
      description: '\u062a\u0627\u0628\u0639 \u0645\u0633\u0627\u0631\u0643 \u0639\u0644\u0649 \u0627\u0644\u062e\u0631\u064a\u0637\u0629\n\u0641\u064a \u0627\u0644\u0648\u0642\u062a \u0627\u0644\u062d\u0642\u064a\u0642\u064a',
    ),
    OnboardingPageView(
      image: 'assets/images/onboarding3.png',
      title:
          '\u0625\u062f\u0627\u0631\u0629 \u0627\u0644\u0631\u0643\u0627\u0628',
      description: '\u062a\u0623\u0643\u062f \u0645\u0646 \u0631\u0643\u0648\u0628 \u062c\u0645\u064a\u0639 \u0627\u0644\u0631\u0643\u0627\u0628',
    ),
  ];
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('has_seen_onboarding', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }

  void next() {
    if (index == pages.length - 1) {
      finish();
    } else {
      controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.topStart,
              child: TextButton(
                onPressed: finish,
                child: const Text(
                  '\u062a\u062e\u0637\u064a',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: pages.length,
                onPageChanged: (value) => setState(() => index = value),
                itemBuilder: (_, page) => pages[page],
              ),
            ),
            OnboardingNavigation(
              current: index,
              total: pages.length,
              isLast: index == pages.length - 1,
              onNext: next,
            ),
          ],
        ),
      ),
    ),
  );
}
