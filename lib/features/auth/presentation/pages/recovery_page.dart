import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_logo.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class RecoveryPage extends StatelessWidget {
  const RecoveryPage({super.key});
  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: AppStrings.recoveryTitle,
    subtitle: AppStrings.recoverySubtitle,
    logo: const AuthLogo(icon: Icons.lock_reset_rounded),
    imageAsset: 'assets/forget password.png',
    fillPanel: true,
    imageInHeader: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthTextField(
          hint: AppStrings.phone,
          icon: Icons.phone_android_rounded,
        ),
        const SizedBox(height: 22),
        AuthButton(
          label: AppStrings.sendCode,
          icon: Icons.send_rounded,
          onPressed: () =>
              Navigator.pushNamed(context, '/verify', arguments: 'recovery'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          child: const Text(
            'اذهب إلى صفحة تسجيل الدخول',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
