import 'package:flutter/material.dart';

import '../widgets/auth_button.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key});
  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'إعادة تعيين كلمة المرور',
    subtitle: 'أنشئ كلمة مرور جديدة لحسابك',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthTextField(
          hint: 'كلمة المرور الجديدة',
          icon: Icons.lock_outline_rounded,
          obscureText: true,
        ),
        const SizedBox(height: 12),
        const AuthTextField(
          hint: 'تأكيد كلمة المرور',
          icon: Icons.lock_reset_rounded,
          obscureText: true,
        ),
        const SizedBox(height: 20),
        AuthButton(
          label: 'حفظ كلمة المرور',
          icon: Icons.check_rounded,
          onPressed: () =>
              Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
        ),
      ],
    ),
  );
}
