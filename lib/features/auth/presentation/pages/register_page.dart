import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/local_storage.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../widgets/document_upload_card.dart';
import '../widgets/registration_steps.dart';
import '../cubit/auth_cubit.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  int step = 0;
  bool obscurePassword = true;
  final Map<String, XFile> uploadedDocuments = {};

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (step < 2) {
      setState(() => step++);
    } else {
      await GetIt.I<LocalStorage>().setString(
        'user_phone',
        phoneController.text.trim(),
      );
      if (!mounted) return;
      await context.read<AuthCubit>().register(
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );
      if (!mounted) return;
      await _sendDocuments();
      if (!mounted) return;
      // A new account does not walk into the app by itself. The session the
      // register call opened is ended on the server, and the driver signs in
      // with the email and password he just chose.
      await context.read<AuthCubit>().logout();
      await GetIt.I<LocalStorage>().setBool('is_signed_in', false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إنشاء الحساب. سجّل الدخول بالإيميل وكلمة المرور اللي كتبتهم.'),
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final panelTop = math.max(size.height * .265, topInset + 172);

    return Directionality(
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
                        'assets/تصميم حساب ثلاثي الأبعاد مع شارة التحقق.png',
                        height: 160,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 22),
                      Text(
                        'إنشاء حساب جديد',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'أكمل الخطوات التالية لإنشاء حسابك',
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
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _AuthTabs(
                              registerSelected: true,
                              onLoginTap: () => Navigator.maybePop(context),
                            ),
                            const SizedBox(height: 22),
                            RegistrationSteps(currentStep: step),
                            const SizedBox(height: 22),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: KeyedSubtree(
                                key: ValueKey(step),
                                child: _content(),
                              ),
                            ),
                            const SizedBox(height: 24),
                            _PrimaryButton(
                              label: step == 2 ? 'إرسال الطلب' : 'التالي',
                              icon: step == 2
                                  ? Icons.send_rounded
                                  : Icons.arrow_back_rounded,
                              onPressed: _next,
                            ),
                            if (step > 0) ...[
                              const SizedBox(height: 6),
                              TextButton.icon(
                                onPressed: () => setState(() => step--),
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.mutedText,
                                ),
                                label: const Text(
                                  'السابق',
                                  style: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 14,
                                  color: AppColors.mutedText,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'بياناتك آمنة معنا',
                                  style: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content() => switch (step) {
    0 => _basicInfo(),
    1 => _documents(),
    _ => _review(),
  };

  // ───────── Step 1: basic info ─────────
  Widget _basicInfo() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _SectionTitle('البيانات الأساسية', Icons.person_rounded),
      const SizedBox(height: 16),
      const _FieldLabel('الاسم الكامل'),
      const SizedBox(height: 8),
      _AuthField(
        controller: nameController,
        hint: 'أحمد محمد علي',
        icon: Icons.person_outline_rounded,
        ltr: false,
        keyboardType: TextInputType.name,
      ),
      const SizedBox(height: 10),
      const _FieldLabel('رقم الهاتف'),
      const SizedBox(height: 8),
      _AuthField(
        controller: phoneController,
        hint: '01012345678',
        icon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
      ),
      const SizedBox(height: 10),
      const _FieldLabel('البريد الإلكتروني'),
      const SizedBox(height: 8),
      _AuthField(
        controller: emailController,
        hint: 'example@gmail.com',
        icon: Icons.mail_outline_rounded,
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 10),
      const _FieldLabel('كلمة المرور'),
      const SizedBox(height: 8),
      _AuthField(
        controller: passwordController,
        hint: '••••••••',
        icon: Icons.lock_outline_rounded,
        obscureText: obscurePassword,
        suffix: IconButton(
          onPressed: () => setState(() => obscurePassword = !obscurePassword),
          icon: Icon(
            obscurePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.text,
          ),
        ),
      ),
    ],
  );

  /// Uploads the chosen documents and hands them to the server for review. A
  /// missing document is reported instead of sending an incomplete application.
  Future<void> _sendDocuments() async {
    const required = [
      'الرقم القومي',
      'الرقم القومي - خلفي',
      'رخصة القيادة',
      'رخصة القيادة - خلفي',
      'الصورة الشخصية',
    ];
    final missing = required.where((key) => !uploadedDocuments.containsKey(key));
    if (missing.isNotEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ناقص: ${missing.join('، ')}')),
      );
      return;
    }
    final source = GetIt.I<AuthRemoteDataSource>();
    try {
      final urls = <String, String>{};
      for (final key in required) {
        final file = uploadedDocuments[key]!;
        urls[key] = await source.uploadDocument(
          filename: file.name.isEmpty ? '$key.jpg' : file.name,
          mimeType: _mimeTypeOf(file.name),
          bytes: await file.readAsBytes(),
        );
      }
      await source.submitApplication(
        nationalIdFront: urls['الرقم القومي']!,
        nationalIdBack: urls['الرقم القومي - خلفي']!,
        licenseFront: urls['رخصة القيادة']!,
        licenseBack: urls['رخصة القيادة - خلفي']!,
        photo: urls['الصورة الشخصية']!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('وصلت مستنداتك، وهيتراجع حسابك')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  static String _mimeTypeOf(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  // ───────── Step 2: documents ─────────
  Widget _documents() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionTitle('رفع المستندات', Icons.description_rounded),
      SizedBox(height: 16),
      DocumentUploadCard(
        title: 'بطاقة الرقم القومي',
        subtitle: '(الوجه الأمامي)',
        icon: Icons.badge_outlined,
        onUploaded: (file) =>
            setState(() => uploadedDocuments['الرقم القومي'] = file),
      ),
      DocumentUploadCard(
        title: 'الرقم القومي - الوجه الخلفي',
        subtitle: '(صورة واضحة)',
        icon: Icons.badge_outlined,
        onUploaded: (file) =>
            setState(() => uploadedDocuments['الرقم القومي - خلفي'] = file),
      ),
      DocumentUploadCard(
        title: 'رخصة القيادة',
        subtitle: '(الوجه الأمامي)',
        icon: Icons.credit_card_rounded,
        onUploaded: (file) =>
            setState(() => uploadedDocuments['رخصة القيادة'] = file),
      ),
      DocumentUploadCard(
        title: 'رخصة القيادة - الوجه الخلفي',
        subtitle: '(صورة واضحة)',
        icon: Icons.credit_card_rounded,
        onUploaded: (file) =>
            setState(() => uploadedDocuments['رخصة القيادة - خلفي'] = file),
      ),
      DocumentUploadCard(
        title: 'الصورة الشخصية',
        subtitle: '(خلفية واضحة)',
        icon: Icons.photo_camera_front_rounded,
        isProfilePhoto: true,
        onUploaded: (file) =>
            setState(() => uploadedDocuments['الصورة الشخصية'] = file),
      ),
    ],
  );

  // ───────── Step 3: review ─────────
  Widget _review() {
    String v(TextEditingController c) =>
        c.text.trim().isEmpty ? '—' : c.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('مراجعة البيانات', Icons.fact_check_rounded),
        const SizedBox(height: 12),
        _ReviewRow('الاسم الكامل', v(nameController)),
        const Divider(color: AppColors.border, height: 1),
        _ReviewRow('رقم الهاتف', v(phoneController)),
        const Divider(color: AppColors.border, height: 1),
        _ReviewRow('البريد الإلكتروني', v(emailController)),
        const SizedBox(height: 16),
        ...uploadedDocuments.entries.map(
          (entry) => _ReviewDocument(title: entry.key, file: entry.value),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F5D9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 20),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'جميع البيانات صحيحة وجاهزة للإرسال',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════ Shared-style widgets ═════════════════════════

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
  Widget build(BuildContext context) => IgnorePointer(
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

class _AuthTabs extends StatelessWidget {
  const _AuthTabs({required this.registerSelected, required this.onLoginTap});
  final bool registerSelected;
  final VoidCallback onLoginTap;

  Widget _tab(String label, bool selected, VoidCallback? onTap) => Expanded(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: selected
            ? BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              )
            : null,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : AppColors.mutedText,
            fontSize: 17,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    height: 52,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Row(
      children: [
        _tab(AppStrings.login, !registerSelected, onLoginTap),
        _tab('إنشاء حساب', registerSelected, null),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.icon);
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: .12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      const SizedBox(width: 10),
      Text(
        title,
        style: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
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

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.hint,
    required this.icon,
    this.controller,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
    this.ltr = true,
  });

  final String hint;
  final IconData icon;
  final TextEditingController? controller;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;

  /// true = أيقونة على الشمال (إيميل/موبايل/باسورد)، false = RTL (اسم بالعربي)
  final bool ltr;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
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

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 20),
        ],
      ),
    ),
  );
}

class _ReviewDocument extends StatelessWidget {
  const _ReviewDocument({required this.title, required this.file});
  final String title;
  final XFile file;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 220,
          child: FutureBuilder(
            future: file.readAsBytes(),
            builder: (context, snapshot) => snapshot.hasData
                ? Image.memory(snapshot.data!, fit: BoxFit.cover)
                : const Center(child: CircularProgressIndicator()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.mutedText, fontSize: 15),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}
