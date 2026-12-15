import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool remember = false;
  bool obscurePassword = true;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() => context.read<AuthCubit>().login(
    emailController.text.trim(),
    passwordController.text,
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    // The white panel has to start below the welcome text, not over it: the
    // header holds a 160-high logo, the headline and two lines of subtitle, so
    // 172 left the last line half hidden behind the card.
    final panelTop = math.max(size.height * .265, topInset + 300);

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.primary,
          body: Stack(
            children: [
              // ───────── Header ─────────
              Container(
                height: panelTop + 40,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [AppColors.primaryDark, AppColors.primary],
                  ),
                ),
              ),
              _HeaderDecor(panelTop: panelTop),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/WhatsApp Image 2026-12-06 at 1.47.22 AM.png',
                          height: 160,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          AppStrings.welcome,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          AppStrings.loginSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ───────── White panel ─────────
              Positioned(
                top: panelTop,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(40),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
                      child: _LoginPanel(
                        emailController: emailController,
                        passwordController: passwordController,
                        remember: remember,
                        obscurePassword: obscurePassword,
                        onRememberChanged: (value) =>
                            setState(() => remember = value),
                        onPasswordVisibilityChanged: () =>
                            setState(() => obscurePassword = !obscurePassword),
                        onLogin: _login,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Decorative dots + soft circles in the header.
class _HeaderDecor extends StatelessWidget {
  const _HeaderDecor({required this.panelTop});
  final double panelTop;

  Widget _dot(double left, double top, double size, double alpha) => Positioned(
    left: left,
    top: top,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    ),
  );

  Widget _blob(double? left, double? right, double top, double size) =>
      Positioned(
        left: left,
        right: right,
        top: top,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: .06),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          _blob(-70, null, panelTop - 110, 210),
          _blob(null, -80, panelTop - 90, 190),
          _dot(24, 46, 4, .75),
          _dot(55, 62, 4, .65),
          _dot(82, 72, 5, .75),
          _dot(41, 90, 5, .7),
          _dot(20, 127, 4, .7),
        ],
      ),
    );
  }
}

class _LoginPanel extends StatelessWidget {
  const _LoginPanel({
    required this.emailController,
    required this.passwordController,
    required this.remember,
    required this.obscurePassword,
    required this.onRememberChanged,
    required this.onPasswordVisibilityChanged,
    required this.onLogin,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool remember;
  final bool obscurePassword;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onPasswordVisibilityChanged;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // ───────── Segmented tabs ─────────
      Container(
        height: 52,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  AppStrings.login,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pushNamed(context, '/register'),
                child: const Center(
                  child: Text(
                    'إنشاء حساب',
                    style: TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),

      // ───────── Email ─────────
      const _FieldLabel('البريد الإلكتروني'),
      const SizedBox(height: 8),
      _LoginField(
        controller: emailController,
        hint: 'example@gmail.com',
        icon: Icons.mail_outline_rounded,
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 20),

      // ───────── Password ─────────
      const _FieldLabel('كلمة المرور'),
      const SizedBox(height: 8),
      _LoginField(
        controller: passwordController,
        hint: '••••••••',
        icon: Icons.lock_outline_rounded,
        obscureText: obscurePassword,
        suffix: IconButton(
          onPressed: onPasswordVisibilityChanged,
          icon: Icon(
            obscurePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.text,
          ),
        ),
      ),
      const SizedBox(height: 16),

      // ───────── Remember / Forgot ─────────
      Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Checkbox(
              value: remember,
              onChanged: (value) => onRememberChanged(value ?? false),
              activeColor: AppColors.primary,
              side: const BorderSide(color: AppColors.text, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            AppStrings.rememberMe,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/recovery'),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              AppStrings.forgotPassword,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 22),

      // ───────── Login button ─────────
      SizedBox(
        height: 54,
        child: ElevatedButton(
          onPressed: onLogin,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child: const Text(
            AppStrings.login,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      const SizedBox(height: 20),
    ],
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: AppColors.text,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _LoginField extends StatelessWidget {
  const _LoginField({
    this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
  });

  final String hint;
  final TextEditingController? controller;
  final IconData icon;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) => Directionality(
    // الحقول LTR زي التصميم: الأيقونة على الشمال والعين على اليمين
    textDirection: TextDirection.ltr,
    child: TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.text, fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.mutedText, fontSize: 16),
        prefixIcon: Icon(icon, color: AppColors.text),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 15,
        ),
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, 1.5),
      ),
    ),
  );
}

/* class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.icon, required this.label});
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) => ElevatedButton.icon(
    onPressed: () {},
    icon: icon,
    label: Text(
      label,
      style: const TextStyle(
        color: AppColors.text,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
    style: ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      minimumSize: const Size(0, 54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
  );
}

/// Google "G" بألوانه الأصلية بدون أي asset.
/// لو عندك SVG/PNG للوجو، بدّل الويدجت دي بـ Image.asset / SvgPicture.
class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (rect) => const SweepGradient(
      colors: [
        Color(0xFF4285F4),
        Color(0xFF4285F4),
        Color(0xFF34A853),
        Color(0xFF34A853),
        Color(0xFFFBBC05),
        Color(0xFFFBBC05),
        Color(0xFFEA4335),
        Color(0xFFEA4335),
        Color(0xFF4285F4),
        Color(0xFF4285F4),
      ],
      stops: [0, .12, .12, .37, .37, .55, .55, .92, .92, 1],
    ).createShader(rect),
    child: const Text(
      'G',
      style: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        height: 1.1,
      ),
    ),
  );
} */
