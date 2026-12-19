import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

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
    await _client
        .from('Notification')
        .update({'Is_Read': true})
        .eq('Notification_ID', id);
  }

  Future<void> markAllAsRead() async {
    await _client
        .from('Notification')
        .update({'Is_Read': true})
        .eq('Is_Read', false);
  }

  //----------------local notifications------------------

  final _local = FlutterLocalNotificationsPlugin();
  bool _localReady = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'overdue_payments',
      'Overdue payments',
      channelDescription: 'Reminders about unpaid bookings',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Safe to call many times; only initialises once.
  Future<void> initLocal() async {
    if (kIsWeb || _localReady) return;

    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _localReady = true;
  }

  /// Immediate pop-up when new overdue payments were just found.
  Future<void> showOverdueAlert(int count) async {
    if (!_localReady) return;
    await _local.show(
      id: 1,
      title: 'Overdue payments',
      body: count == 1
          ? '1 new payment is overdue'
          : '$count new payments are overdue',
      notificationDetails: _details,
    );
  }

  /// Daily 9 am reminder while unread overdue notifications exist.
  Future<void> scheduleDailyReminder(int unreadCount) async {
    if (!_localReady) return;
    await _local.cancel(id: 2);
    if (unreadCount == 0) return;

    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);
    if (next.isBefore(now)) next = next.add(const Duration(days: 1));

    await _local.zonedSchedule(
      id: 2,
      title: 'Overdue payments',
      body: 'You have $unreadCount unread overdue payment notifications',
      scheduledDate: next,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeat daily
    );
  }
}
