import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/widgets/auth_background.dart';
import '../widgets/chat_bubble.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    this.passengerName =
        '\u0623\u062d\u0645\u062f \u0645\u062d\u0645\u062f \u0639\u0644\u064a',
  });
  final String passengerName;
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();
  final scrollController = ScrollController();
  final messages = <_Message>[
    const _Message(
      '\u0627\u0644\u0633\u0644\u0627\u0645 \u0639\u0644\u064a\u0643\u0645\u060c \u0623\u0646\u0627 \u0641\u064a \u0627\u0646\u062a\u0638\u0627\u0631\u0643 \u0639\u0646\u062f \u0628\u0648\u0627\u0628\u0629 \u0627\u0644\u062c\u0627\u0645\u0639\u0629 \u0627\u0644\u0631\u0626\u064a\u0633\u064a\u0629.',
      '09:36 \u0635',
      false,
    ),
    const _Message(
      '\u0648\u0639\u0644\u064a\u0643\u0645 \u0627\u0644\u0633\u0644\u0627\u0645\u060c \u0648\u0635\u0644\u062a \u0644\u0644\u0645\u0648\u0642\u0639 \u0648\u0633\u0623\u0643\u0648\u0646 \u0639\u0646\u062f\u0643 \u062e\u0644\u0627\u0644 \u062f\u0642\u0627\u0626\u0642.',
      '09:38 \u0635',
      true,
    ),
    const _Message(
      '\u062a\u0645\u0627\u0645\u060c \u0634\u0643\u0631\u0627 \u0644\u0643.',
      '09:39 \u0635',
      false,
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void sendMessage() {
    final text = controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    setState(() {
      messages.add(_Message(text, '\u0627\u0644\u0622\u0646', true));
      controller.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      resizeToAvoidBottomInset: true,
      body: AuthBackground(
        overlayOpacity: .12,
        child: SafeArea(
          child: Column(
            children: [
              _header(context),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  itemCount: messages.length,
                  itemBuilder: (_, index) {
                    final item = messages[index];
                    return ChatBubble(
                      message: item.text,
                      time: item.time,
                      isMine: item.isMine,
                    );
                  },
                ),
              ),
              _composer(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 2),
    ),
  );

  Widget _header(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 8, 16, 10),
    decoration: const BoxDecoration(
      color: Color(0xF7FFFCF8),
      boxShadow: [BoxShadow(color: Color(0x12000000), blurRadius: 8)],
    ),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_forward_ios_rounded),
        ),
        const CircleAvatar(
          radius: 24,
          backgroundColor: Color(0xFFB7C2D2),
          child: Icon(Icons.person_rounded, color: Colors.white, size: 34),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.passengerName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              const Row(
                children: [
                  Icon(Icons.circle, color: Colors.green, size: 9),
                  SizedBox(width: 4),
                  Text(
                    '\u0645\u062a\u0635\u0644 \u0627\u0644\u0622\u0646',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {},
          tooltip: 'Call',
          icon: const Icon(Icons.phone_outlined, color: AppColors.primary),
        ),
      ],
    ),
  );

  Widget _composer() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
    child: Row(
      children: [
        IconButton(
          onPressed: () {},
          tooltip: 'Attach',
          icon: const Icon(Icons.attach_file_rounded, color: AppColors.primary),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => sendMessage(),
            decoration: InputDecoration(
              hintText: '\u0627\u0643\u062a\u0628 \u0631\u0633\u0627\u0644\u062a\u0643 \u0647\u0646\u0627...',
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: sendMessage,
            tooltip: 'Send',
            color: Colors.white,
            icon: const Icon(Icons.send_rounded),
          ),
        ),
      ],
    ),
  );
}

class _Message {
  const _Message(this.text, this.time, this.isMine);
  final String text;
  final String time;
  final bool isMine;
}
