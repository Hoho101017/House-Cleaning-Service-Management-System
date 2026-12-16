import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:housekeeping_management_system/services/notification_service.dart.';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(Supabase.instance.client),
);

class NotificationState {
  final List<AppNotification> items;
  final bool loading;
  final String? error;
  const NotificationState({this.items = const [], this.loading = false, this.error});

  int get unreadCount => items.where((n) => !n.isRead).length;
}

class NotificationNotifier extends Notifier<NotificationState> {
  @override
  NotificationState build() => const NotificationState();

  NotificationService get _service => ref.read(notificationServiceProvider);

  /// Check for new overdue payments, then reload the list.
  Future<void> refresh() async {
    state = NotificationState(items: state.items, loading: true);
    try {
      await _service.checkOverduePayments();
      state = NotificationState(items: await _service.getNotifications());
    } catch (e) {
      state = NotificationState(
        items: state.items,
        error: 'Could not load notifications. Please try again.',
      );
    }
  }

  Future<void> markRead(AppNotification n) async {
    if (n.isRead) return;
    await _service.markAsRead(n.id);
    state = NotificationState(items: await _service.getNotifications());
  }

  Future<void> markAllRead() async {
    await _service.markAllAsRead();
    state = NotificationState(items: await _service.getNotifications());
  }
}

final notificationProvider =
    NotifierProvider<NotificationNotifier, NotificationState>(NotificationNotifier.new);