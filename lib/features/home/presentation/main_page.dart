import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/navigation_provider.dart';
import '../../../core/widgets/bottom_navigation_bar.dart';

import 'home_page.dart';
import '../../bookings/presentation/screens/booking_schedule_screen.dart';
import '../../workload/presentation/screens/workload_page.dart';
import '../../finance/presentation/screens/expenses_page.dart';
import 'package:housekeeping_management_system/features/bookings/presentation/screens/create_booking_screen.dart';
class MainPage extends ConsumerWidget {
  const MainPage({super.key});

  static const List<Widget> _pages = [
    HomePage(),
    BookingTimetableScreen(),
    CreateBookingScreen(),
    WorkerWorkloadPage(),
    ExpensesPage(),

  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationProvider);

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: _pages),
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}
