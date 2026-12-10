import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_strings.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool remember = true;
  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: AppStrings.welcome,
    subtitle: AppStrings.loginSubtitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthTextField(
          hint: AppStrings.phoneOrUsername,
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 12),
        const AuthTextField(
          hint: AppStrings.password,
          icon: Icons.lock_outline_rounded,
          obscureText: true,
        ),
        Row(
          children: [
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/recovery'),
              child: const Text(AppStrings.forgotPassword),
            ),
            const Spacer(),
            Checkbox(
              value: remember,
              onChanged: (v) => setState(() => remember = v ?? false),
              activeColor: Colors.deepOrange,
            ),
            const Text(AppStrings.rememberMe),
          ],
        ),
        const SizedBox(height: 8),
        AuthButton(
          label: AppStrings.login,
          icon: Icons.login_rounded,
          onPressed: () async {
            final preferences = await SharedPreferences.getInstance();
            await preferences.setBool('is_signed_in', true);
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
            }
          },
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppStrings.noAccount,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text(AppStrings.register),
            ),
          ],
        ),
      ],
    ),
  );
}
