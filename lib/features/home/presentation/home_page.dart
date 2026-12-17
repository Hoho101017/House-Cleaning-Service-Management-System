import 'package:material_ui/material_ui.dart';
import 'package:housekeeping_management_system/core/named_routes/app_routes.dart';
import 'package:housekeeping_management_system/core/widgets/notification_bell.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // ------------------ COLOUR THEME ------------------

  static const Color primaryIndigo = Color(0xFF1A237E);
  static const Color darkIndigo = Color(0xFF0D164F);
  static const Color lightIndigo = Color(0xFFE8EAF6);

  static const Color secondaryYellow = Color(0xFFFBC02D);
  static const Color lightYellow = Color(0xFFFFF8E1);

  static const Color backgroundColor = Color(0xFFF5F6FC);
  static const Color darkText = Color(0xFF263238);
  static const Color greyText = Color(0xFF757B91);

  // ------------------ DASHBOARD MODULES ------------------

  static const List<Map<String, dynamic>> modules = [
    {'title': 'Customer Profile', 'icon': Icons.people_alt_rounded},
    {'title': 'Worker Profile', 'icon': Icons.badge_rounded},
    {'title': 'Booking & Scheduling', 'icon': Icons.calendar_month_rounded},
    {'title': 'Worker Workload', 'icon': Icons.work_history_rounded},
    {'title': 'Payment Tracking', 'icon': Icons.account_balance_wallet_rounded},
    {'title': 'Worker Salary', 'icon': Icons.payments_rounded},
    {'title': 'Business Expenses', 'icon': Icons.receipt_long_rounded},
    {'title': 'Monthly Cash Flow', 'icon': Icons.bar_chart_rounded},
  ];

  // ------------------ MESSAGE ------------------

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: primaryIndigo,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ------------------ MODULE CARD ------------------

  Widget _buildModuleCard(BuildContext context, Map<String, dynamic> module) {
    return Card(
      elevation: 2,
      shadowColor: primaryIndigo.withValues(alpha: 0.08),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          switch (module['title']) {
            case 'Customer Profile':
              Navigator.pushNamed(context, AppRoutes.customerProfile);
              break;

            case 'Worker Profile':
              Navigator.pushNamed(context, AppRoutes.workerProfile);
              break;

            case 'Booking & Scheduling':
              Navigator.pushNamed(context, AppRoutes.bookingSchedule);
              break;

            case 'Payment Tracking':
              Navigator.pushNamed(context, AppRoutes.paymentTracking);
              break;

            default:
              _showMessage(context, '${module['title']} selected');
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Module icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: lightYellow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  module['icon'] as IconData,
                  color: primaryIndigo,
                  size: 25,
                ),
              ),

              const Spacer(),

              // Module title
              Text(
                module['title'] as String,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------ WELCOME BANNER ------------------

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      height: 220,
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: darkIndigo.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
        image: const DecorationImage(
          image: AssetImage('assets/images/homepage_card.png'),
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
      child: ClipRRect(
        child: Stack(
          children: [
            // Dark background overlay
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      darkIndigo.withValues(alpha: 0.88),
                      darkIndigo.withValues(alpha: 0.65),
                      darkIndigo.withValues(alpha: 0.12),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),

            // Welcome banner content
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // System title and notification bell
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'HKMS',
                            maxLines: 2,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        NotificationBell(
                          key: const Key('notification_bell'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    // Administrator label
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: secondaryYellow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'ADMINISTRATOR',
                        style: TextStyle(
                          color: darkIndigo,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),

                    // Main welcome heading
                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Welcome description
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 225),
                      child: Text(
                        'Manage your housekeeping business with ease.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  // ------------------ MAIN BUILD ------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // Dashboard content
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome banner
              _buildWelcomeBanner(),

              const SizedBox(height: 25),

              // Section heading and module cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section heading
                    const Text(
                      'Management Modules',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Eight module cards
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: modules.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (context, index) {
                        return _buildModuleCard(context, modules[index]);
                      },
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
