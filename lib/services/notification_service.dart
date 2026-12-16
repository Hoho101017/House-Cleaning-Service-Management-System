import 'package:supabase_flutter/supabase_flutter.dart';

class AppNotification {
  final int id;
  final int paymentId;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.paymentId,
    required this.message,
    required this.createdAt,
    required this.isRead,
  });

  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
        id: m['Notification_ID'] as int,
        paymentId: m['Payment_ID'] as int,
        message: (m['Notification_Message'] as String?) ?? '',
        createdAt: DateTime.parse(m['Create_At'] as String),
        isRead: m['Is_Read'] == true,
      );
}

/// Overdue-payment notifications (FR-11). Rules live in the database
/// function generate_overdue_notifications(); this class only calls it.
class NotificationService {
  NotificationService(this._client);
  final SupabaseClient _client;

  /// Creates notifications for newly overdue payments; returns how many.
  Future<int> checkOverduePayments() async {
    final result = await _client.rpc('generate_overdue_notifications');
    return result as int;
  }

  Future<List<AppNotification>> getNotifications() async {
    final rows = await _client
        .from('Notification')
        .select()
        .order('Create_At', ascending: false);
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<void> markAsRead(int id) async {
    await _client.from('Notification').update({'Is_Read': true}).eq('Notification_ID', id);
  }

  Future<void> markAllAsRead() async {
    await _client.from('Notification').update({'Is_Read': true}).eq('Is_Read', false);
  }
}