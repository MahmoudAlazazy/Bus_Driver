import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_scaffold.dart';

class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key});
  @override
  Widget build(BuildContext context) {
    final mode = ModalRoute.of(context)?.settings.arguments as String?;
    return AuthScaffold(
      imageAsset: 'assets/write otp.png',
      fillPanel: true,
      title: 'تأكيد البريد الإلكتروني',
      subtitle:
          'أدخل رمز التحقق المرسل إلى بريدك الإلكتروني\nahmed@example.com',
      child: Column(
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                6,
                (i) => SizedBox(
                  width: 45,
                  child: TextField(
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '00:45  إعادة إرسال الرمز خلال',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          AuthButton(
            label: AppStrings.verify,
            onPressed: () => mode == 'recovery'
                ? Navigator.pushReplacementNamed(context, '/reset-password')
                : Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (_) => false,
                  ),
          ),
          const SizedBox(height: 18),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text(AppStrings.resendCode),
          ),
        ],
      ),
    );
  }
}
