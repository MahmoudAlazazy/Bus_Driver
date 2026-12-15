import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/driver_notification.dart';
import '../../../home/domain/repositories/driver_repository.dart';

/// The driver's notification feed, read from the API.
final class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final DriverRepository _repository;

  Future<void> load() async {
    emit(NotificationsState(items: state.items, loading: true));
    try {
      final items = await _repository.notifications();
      emit(NotificationsState(items: items));
    } on ApiException catch (error) {
      emit(NotificationsState(items: state.items, error: error.message));
    } on Exception catch (error) {
      emit(NotificationsState(items: state.items, error: error.toString()));
    }
  }

  Future<void> markRead(String id) async {
    try {
      await _repository.markRead(id);
      await load();
    } on Exception catch (error) {
      emit(NotificationsState(items: state.items, error: error.toString()));
    }
  }

  Future<void> markAllRead() async {
    try {
      await _repository.markAllRead();
      await load();
    } on Exception catch (error) {
      emit(NotificationsState(items: state.items, error: error.toString()));
    }
  }
}

class NotificationsState {
  const NotificationsState({this.items = const [], this.loading = false, this.error});

  final List<DriverNotification> items;
  final bool loading;
  final String? error;

  int get unreadCount => items.where((item) => !item.read).length;
}
