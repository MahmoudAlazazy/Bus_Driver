import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/domain/repositories/driver_repository.dart';
import '../../domain/entities/chat_thread.dart';

/// The driver's conversations.
final class ThreadsCubit extends Cubit<ThreadsState> {
  ThreadsCubit(this._repository) : super(const ThreadsState());

  final DriverRepository _repository;

  Future<void> load() async {
    emit(ThreadsState(threads: state.threads, loading: true));
    try {
      final threads = await _repository.threads();
      emit(ThreadsState(threads: threads));
    } on Exception catch (error) {
      emit(ThreadsState(threads: state.threads, error: error.toString()));
    }
  }
}

class ThreadsState {
  const ThreadsState({this.threads = const [], this.loading = false, this.error});

  final List<ChatThread> threads;
  final bool loading;
  final String? error;
}

/// One conversation: its messages, and sending a new one.
final class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repository, {required this.threadId}) : super(const ChatState());

  final DriverRepository _repository;
  final String threadId;

  Future<void> load() async {
    emit(ChatState(messages: state.messages, loading: state.messages.isEmpty));
    try {
      final messages = await _repository.threadMessages(threadId);
      await _repository.markThreadRead(threadId);
      emit(ChatState(messages: messages));
    } on Exception catch (error) {
      emit(ChatState(messages: state.messages, error: error.toString()));
    }
  }

  Future<bool> send(String body) async {
    final text = body.trim();
    if (text.isEmpty) return false;
    try {
      final message = await _repository.sendMessage(threadId, text);
      emit(ChatState(messages: [...state.messages, message]));
      return true;
    } on Exception catch (error) {
      emit(ChatState(messages: state.messages, error: error.toString()));
      return false;
    }
  }
}

class ChatState {
  const ChatState({this.messages = const [], this.loading = false, this.error});

  final List<ChatMessage> messages;
  final bool loading;
  final String? error;
}
