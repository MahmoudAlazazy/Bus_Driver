import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/widgets/auth_background.dart';
import '../widgets/chat_bubble.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../../home/domain/repositories/driver_repository.dart';
import '../../domain/entities/chat_thread.dart';
import '../cubit/chat_cubit.dart';

/// The driver's messages: the list of conversations, and one conversation when
/// a thread is given. Everything here comes from /threads.
class ChatPage extends StatelessWidget {
  const ChatPage({super.key, this.threadId, this.otherName});

  final String? threadId;
  final String? otherName;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: threadId == null
        ? const _ThreadList()
        : _Conversation(threadId: threadId!, otherName: otherName ?? ''),
  );
}

class _ThreadList extends StatefulWidget {
  const _ThreadList();

  @override
  State<_ThreadList> createState() => _ThreadListState();
}

class _ThreadListState extends State<_ThreadList> {
  late final ThreadsCubit _cubit = ThreadsCubit(GetIt.I<DriverRepository>());
  StreamSubscription<ThreadsState>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = _cubit.stream.listen((_) {
      if (mounted) setState(() {});
    });
    _cubit.load();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _cubit.state;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Text(
                    'الرسايل',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            Expanded(
              child: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : state.threads.isEmpty
                      ? Center(
                          child: Text(
                            state.error ?? 'مفيش رسايل لسه',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                          itemCount: state.threads.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final thread = state.threads[index];
                            return ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              tileColor: Theme.of(context).colorScheme.surface,
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFB7C2D2),
                                child: Icon(Icons.person_rounded, color: Colors.white),
                              ),
                              title: Text(
                                thread.otherName.isEmpty ? 'راكب' : thread.otherName,
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                              subtitle: Text(
                                thread.lastMessage ?? 'لسه مفيش رسايل',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: thread.unread > 0
                                  ? CircleAvatar(
                                      radius: 11,
                                      backgroundColor: AppColors.primary,
                                      child: Text(
                                        '${thread.unread}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    )
                                  : null,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ChatPage(
                                    threadId: thread.id,
                                    otherName: thread.otherName,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 2),
    );
  }
}

class _Conversation extends StatefulWidget {
  const _Conversation({required this.threadId, required this.otherName});

  final String threadId;
  final String otherName;

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  late final ChatCubit _cubit = ChatCubit(
    GetIt.I<DriverRepository>(),
    threadId: widget.threadId,
  );
  StreamSubscription<ChatState>? _subscription;
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _subscription = _cubit.stream.listen((_) {
      if (!mounted) return;
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    });
    _cubit.load();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _cubit.close();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    await _cubit.send(text);
  }

  @override
  Widget build(BuildContext context) {
    final state = _cubit.state;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          widget.otherName.isEmpty ? 'محادثة' : widget.otherName,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : state.messages.isEmpty
                    ? Center(
                        child: Text(
                          state.error ?? 'ابدأ الكلام مع الراكب',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      )
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                        itemCount: state.messages.length,
                        itemBuilder: (_, index) {
                          final message = state.messages[index];
                          return ChatBubble(
                            message: message.body,
                            time: _time(message),
                            isMine: message.mine,
                          );
                        },
                      ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'اكتب رسالتك',
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _time(ChatMessage message) {
    final at = message.sentAt?.toLocal();
    if (at == null) return '';
    final hour = at.hour % 12 == 0 ? 12 : at.hour % 12;
    return '$hour:${at.minute.toString().padLeft(2, '0')}';
  }
}
