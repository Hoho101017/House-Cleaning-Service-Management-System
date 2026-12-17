import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:housekeeping_management_system/features/notifications/providers/notifications_provider.dart';
import 'package:housekeeping_management_system/core/named_routes/app_routes.dart';

class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(notificationProvider.select((s) => s.unreadCount));
    return IconButton(
      tooltip: unread == 0 ? 'Notifications' : '$unread unread notifications',
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
    );
  }
}