import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_scaffold.dart';

/// The emailed code. It is confirmed against the server; a wrong or expired
/// code keeps the driver here with the server's own message.
class VerifyPage extends StatefulWidget {
  const VerifyPage({super.key});

  @override
  State<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage> {
  final _boxes = List.generate(6, (_) => TextEditingController());
  final _focus = List.generate(6, (_) => FocusNode());
  Timer? _timer;
  int _seconds = 45;
  bool _busy = false;
  String? _error;

  String get _email =>
      ModalRoute.of(context)?.settings.arguments as String? ?? '';

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds = 45;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) {
        timer.cancel();
      } else if (mounted) {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _boxes) {
      c.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code => _boxes.map((c) => c.text.trim()).join();

  Future<void> _verify() async {
    if (_code.length != 6) {
      setState(() => _error = 'أدخل الستة أرقام كلها');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final cubit = context.read<AuthCubit>();
    await cubit.verifyEmail(_email, _code);
    if (!mounted) return;
    setState(() => _busy = false);
    final state = cubit.state;
    if (state is AuthFailure) {
      setState(() => _error = state.message);
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
  }

  Future<void> _resend() async {
    final message = await context.read<AuthCubit>().resendCode(_email);
    if (!mounted) return;
    if (message == null) {
      _startTimer();
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال كود جديد على بريدك')),
      );
    } else {
      setState(() => _error = message);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    imageAsset: 'assets/write otp.png',
    fillPanel: true,
    title: 'تأكيد البريد الإلكتروني',
    subtitle: _email.isEmpty
        ? 'أدخل رمز التحقق المرسل إلى بريدك الإلكتروني'
        : 'أدخل رمز التحقق المرسل إلى بريدك الإلكتروني\n$_email',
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
                  controller: _boxes[i],
                  focusNode: _focus[i],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty && i < 5) _focus[i + 1].requestFocus();
                    if (value.isEmpty && i > 0) _focus[i - 1].requestFocus();
                  },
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
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          _seconds > 0
              ? '00:${_seconds.toString().padLeft(2, '0')}  إعادة إرسال الرمز خلال'
              : 'تقدر تطلب رمز جديد',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 20),
        AuthButton(
          label: AppStrings.verify,
          onPressed: _verify,
        ),
        const SizedBox(height: 18),
        TextButton.icon(
          onPressed: _busy || _seconds > 0 ? null : _resend,
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text(AppStrings.resendCode),
        ),
      ],
    ),
  );
}
