import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/document_upload_card.dart';
import '../widgets/registration_panel.dart';
import '../widgets/registration_steps.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  int step = 0;
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void next() {
    if (step < 2) {
      setState(() => step++);
    } else {
      Navigator.pushNamed(context, '/verify', arguments: 'register');
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: AuthBackground(
        overlayOpacity: .04,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 42),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 15, 20, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      children: [
                        RegistrationSteps(currentStep: step),
                        const SizedBox(height: 18),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _content(),
                        ),
                        const SizedBox(height: 18),
                        AuthButton(
                          label: step == 2
                              ? '\u0625\u0631\u0633\u0627\u0644 \u0627\u0644\u0637\u0644\u0628'
                              : '\u0627\u0644\u062a\u0627\u0644\u064a',
                          icon: step == 2
                              ? Icons.send_rounded
                              : Icons.arrow_back_rounded,
                          onPressed: next,
                        ),
                        if (step > 0)
                          TextButton.icon(
                            onPressed: () => setState(() => step--),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text(
                              '\u0627\u0644\u0633\u0627\u0628\u0642',
                            ),
                          ),
                        const SizedBox(height: 8),
                        const Text(
                          '\u0628\u064a\u0627\u0646\u0627\u062a\u0643 \u0622\u0645\u0646\u0629 \u0645\u0639\u0646\u0627',
                          style: TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _content() => switch (step) {
    0 => RegistrationPanel(
      title: '\u0627\u0644\u0628\u064a\u0627\u0646\u0627\u062a \u0627\u0644\u0623\u0633\u0627\u0633\u064a\u0629',
      icon: Icons.person_rounded,
      child: Column(
        children: [
          AuthTextField(
            hint: '\u0627\u0644\u0627\u0633\u0645 \u0627\u0644\u0643\u0627\u0645\u0644',
            icon: Icons.person_outline_rounded,
            controller: nameController,
          ),
          const SizedBox(height: 10),
          AuthTextField(
            hint: '\u0631\u0642\u0645 \u0627\u0644\u0647\u0627\u062a\u0641',
            icon: Icons.phone_outlined,
            controller: phoneController,
          ),
          const SizedBox(height: 10),
          const AuthTextField(
            hint: '\u0627\u0644\u0628\u0631\u064a\u062f \u0627\u0644\u0625\u0644\u0643\u062a\u0631\u0648\u0646\u064a',
            icon: Icons.email_outlined,
          ),
          const SizedBox(height: 10),
          const AuthTextField(
            hint:
                '\u0643\u0644\u0645\u0629 \u0627\u0644\u0645\u0631\u0648\u0631',
            icon: Icons.lock_outline_rounded,
            obscureText: true,
          ),
        ],
      ),
    ),
    1 => RegistrationPanel(
      title: '\u0631\u0641\u0639 \u0627\u0644\u0645\u0633\u062a\u0646\u062f\u0627\u062a',
      icon: Icons.description_rounded,
      child: Column(
        children: const [
          DocumentUploadCard(
            title: '\u0628\u0637\u0627\u0642\u0629 \u0627\u0644\u0631\u0642\u0645 \u0627\u0644\u0642\u0648\u0645\u064a',
            subtitle: '(\u0648\u062c\u0647 \u0623\u0645\u0627\u0645\u064a \u0648\u062e\u0644\u0641\u064a)',
            icon: Icons.badge_outlined,
          ),
          DocumentUploadCard(
            title: '\u0631\u062e\u0635\u0629 \u0627\u0644\u0642\u064a\u0627\u062f\u0629',
            subtitle: '(\u0648\u062c\u0647 \u0623\u0645\u0627\u0645\u064a \u0648\u062e\u0644\u0641\u064a)',
            icon: Icons.credit_card_rounded,
          ),
          DocumentUploadCard(
            title: '\u0627\u0644\u0635\u0648\u0631\u0629 \u0627\u0644\u0634\u062e\u0635\u064a\u0629',
            subtitle: '(\u062e\u0644\u0641\u064a\u0629 \u0648\u0627\u0636\u062d\u0629)',
            icon: Icons.photo_camera_front_rounded,
          ),
        ],
      ),
    ),
    2 => _review(),
    _ => _review(),
  };

  Widget _review() => RegistrationPanel(
    title: '\u0645\u0631\u0627\u062c\u0639\u0629 \u0627\u0644\u0628\u064a\u0627\u0646\u0627\u062a',
    icon: Icons.fact_check_rounded,
    child: Column(
      children: [
        _row(
          '\u0627\u0644\u0627\u0633\u0645 \u0627\u0644\u0643\u0627\u0645\u0644',
          nameController.text.isEmpty
              ? '\u0623\u062d\u0645\u062f \u0645\u062d\u0645\u062f \u0639\u0644\u064a'
              : nameController.text,
        ),
        _row(
          '\u0631\u0642\u0645 \u0627\u0644\u0647\u0627\u062a\u0641',
          phoneController.text.isEmpty ? '01012345678' : phoneController.text,
        ),
        _row(
          '\u0627\u0644\u0628\u0631\u064a\u062f \u0627\u0644\u0625\u0644\u0643\u062a\u0631\u0648\u0646\u064a',
          'ahmed@example.com',
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F5D9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 18),
              SizedBox(width: 6),
              Text(
                '\u062c\u0645\u064a\u0639 \u0627\u0644\u0628\u064a\u0627\u0646\u0627\u062a \u0635\u062d\u064a\u062d\u0629 \u0648\u062c\u0627\u0647\u0632\u0629 \u0644\u0644\u0625\u0631\u0633\u0627\u0644',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.mutedText)),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}
