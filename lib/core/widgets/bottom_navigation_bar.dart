import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/core/providers/navigation_provider.dart';
import 'package:housekeeping_management_system/features/notifications/providers/notifications_provider.dart';

class BottomNavBar extends ConsumerWidget {
  const BottomNavBar({super.key});

  static const Color primaryIndigo = Color(0xFF0D164F);
  static const Color secondaryYellow = Color(0xFFFBC02D);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationProvider);

    final items = [
      (Icons.home_outlined, Icons.home, 'Home'),
      (Icons.calendar_month_outlined, Icons.calendar_month, 'Bookings'),
      (Icons.groups_outlined, Icons.groups, 'Workload'),
      (Icons.receipt_long_outlined, Icons.receipt_long, 'Expenses'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: primaryIndigo.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (index) {
            final isSelected = currentIndex == index;
            final item = items[index];

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  ref
                      .read(navigationProvider.notifier)
                      .changeTab(index);

                  // Refresh notifications when Home is selected
                  if (index == 0) {
                    ref
                        .read(notificationProvider.notifier)
                        .refresh();
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primaryIndigo
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? item.$2 : item.$1,
                        color: isSelected
                            ? secondaryYellow
                            : primaryIndigo,
                        size: 23,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isSelected
                              ? secondaryYellow
                              : primaryIndigo,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
