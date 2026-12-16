import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/core/providers/navigation_provider.dart';

import 'package:housekeeping_management_system/features/notifications/providers/notifications_provider.dart';

class BottomNavBar extends ConsumerWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationProvider);

    return BottomNavigationBar(
      currentIndex: currentIndex,

      onTap: (index) {
        ref.read(navigationProvider.notifier).changeTab(index);
        if (index == 0) {
          ref.read(notificationProvider.notifier).refresh();
        }
      },

      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFFFBC02D),
      unselectedItemColor: Colors.indigo[900],

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_month_outlined),
          activeIcon: Icon(Icons.calendar_month),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.groups_outlined),
          activeIcon: Icon(Icons.groups),
          label: 'Workload',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Expenses',
        ),
      ],
    );
  }
}
