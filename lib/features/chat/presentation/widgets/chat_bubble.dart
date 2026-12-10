import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.time,
    required this.isMine,
  });
  final String message;
  final String time;
  final bool isMine;

  @override
  Widget build(BuildContext context) => Align(
    alignment: isMine
        ? AlignmentDirectional.centerStart
        : AlignmentDirectional.centerEnd,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 300),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
      decoration: BoxDecoration(
        color: isMine ? AppColors.primary : const Color(0xFFFFFCF8),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isMine ? 4 : 18),
          bottomRight: Radius.circular(isMine ? 18 : 4),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            message,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: isMine ? Colors.white : AppColors.text,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: TextStyle(
              color: isMine ? Colors.white70 : AppColors.mutedText,
              fontSize: 10,
            ),
          ),
        ],
      ),
    ),
  );
}
