import 'package:material_ui/material_ui.dart';

import '../../features/home/presentation/home_page.dart';
import '../../features/home/presentation/main_page.dart';
import '../../features/authentication/presentation/screens/login_page.dart';
import '../../features/authentication/presentation/screens/signup_page.dart';
import '../../features/customer/presentation/screens/customer_profile.dart';
import '../../features/worker/presentation/screens/worker_profile.dart';
import '../../features/bookings/presentation/screens/booking_schedule_screen.dart';
import '../../features/payments/presentation/payment_tracking_page.dart';
import '../../features/notifications/presentation/notifications_page.dart';

class AppRoutes {
  static const home = '/';
  static const dashboard = '/dashboard';
  static const login = '/login';
  static const signup = '/signup';
  static const customerProfile = '/customer-profile';
  static const workerProfile = '/worker-profile';
  static const bookingSchedule = '/booking-schedule';
  static const paymentTracking = '/payment-tracking';
  static const notifications = '/notifications';

  static final Map<String, WidgetBuilder> routes = {
    home: (_) => const MainPage(),
    dashboard: (_) => const HomePage(),
    login: (_) => const LoginPage(),
    signup: (_) => const SignUpPage(),
    customerProfile: (_) => const CustomerProfilePage(),
    workerProfile: (_) => const WorkerProfilePage(),
    bookingSchedule: (_) => const BookingTimetableScreen(),
    paymentTracking: (_) => const PaymentTrackingPage(),
    notifications: (_) => const NotificationsPage(),
  };
}
