import 'package:flutter/material.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.message = 'حدث خطأ'});
  final String message;

  @override
  Widget build(BuildContext context) => Text(message);
}
