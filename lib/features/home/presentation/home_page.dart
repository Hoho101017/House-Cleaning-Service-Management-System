import 'package:material_ui/material_ui.dart';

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
    {
      'title': 'Customer Profile',
      'subtitle': 'Manage customers',
      'icon': Icons.people_alt_rounded,
    },
    {
      'title': 'Worker Profile',
      'subtitle': 'Manage workers',
      'icon': Icons.badge_rounded,
    },
    {
      'title': 'Booking & Scheduling',
      'subtitle': 'Manage bookings',
      'icon': Icons.calendar_month_rounded,
    },
    {
      'title': 'Worker Workload',
      'subtitle': 'Track assignments',
      'icon': Icons.work_history_rounded,
    },
    {
      'title': 'Payment Tracking',
      'subtitle': 'Monitor payments',
      'icon': Icons.account_balance_wallet_rounded,
    },
    {
      'title': 'Worker Salary',
      'subtitle': 'Manage salaries',
      'icon': Icons.payments_rounded,
    },
    {
      'title': 'Business Expenses',
      'subtitle': 'Track expenses',
      'icon': Icons.receipt_long_rounded,
    },
    {
      'title': 'Monthly Cash Flow',
      'subtitle': 'View finances',
      'icon': Icons.bar_chart_rounded,
    },
  ];

  // ------------------ MESSAGE ------------------

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: primaryIndigo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ------------------ MODULE CARD ------------------

  Widget _buildModuleCard(
      BuildContext context,
      Map<String, dynamic> module,
      ) {
    return Card(
      elevation: 2,
      shadowColor: primaryIndigo.withOpacity(0.08),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          _showMessage(
            context,
            '${module['title']} selected',
          );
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

              const SizedBox(height: 5),

              // Module subtitle
              Text(
                module['subtitle'] as String,
                style: const TextStyle(
                  fontSize: 11,
                  color: greyText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              // Arrow indicator
              const Align(
                alignment: Alignment.centerRight,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: secondaryYellow,
                  size: 20,
                ),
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
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF3949AB),
            Color(0xFF1A237E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryIndigo.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome Back!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Manage your housekeeping business with ease',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: secondaryYellow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Admin Dashboard',
              style: TextStyle(
                color: darkIndigo,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------ MAIN BUILD ------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // App bar
      appBar: AppBar(
        backgroundColor: primaryIndigo,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Housekeeping Management System',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              _showMessage(context, 'Notifications selected');
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // Dashboard content
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome banner
              _buildWelcomeBanner(),

              const SizedBox(height: 25),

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
                  return _buildModuleCard(
                    context,
                    modules[index],
                  );
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
