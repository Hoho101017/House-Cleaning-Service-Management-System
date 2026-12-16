//Temporary screen for testing.
//Actual page will be the user details page
//This will be deleted once user details page is done.


import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/booking_provider.dart';
import '../../services/auto_scheduling_service.dart';

class AutoSchedulingScreen extends ConsumerStatefulWidget {
  final int customerId;

  const AutoSchedulingScreen({
    super.key,
    required this.customerId,
  });

  @override
  ConsumerState<AutoSchedulingScreen> createState() =>
      _AutoSchedulingScreenState();
}

class _AutoSchedulingScreenState
    extends ConsumerState<AutoSchedulingScreen> {
  static const Color primaryIndigo = Color(0xFF1A237E);
  static const Color secondaryYellow = Color(0xFFFBC02D);
  static const Color backgroundColor = Color(0xFFF5F6FC);

  final AutoSchedulingService _autoSchedulingService =
  AutoSchedulingService();

  bool _isLoading = true;
  bool _isProcessing = false;

  String? _autoScheduleId;

  Map<String, dynamic> _regularCustomer = {};
  Map<String, dynamic> _customerDetails = {};

  @override
  void initState() {
    super.initState();
    _loadScreenData();
  }

  // LOAD CUSTOMER DETAILS AND SCHEDULING STATUS

  Future<void> _loadScreenData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Retrieve regular customer details from Supabase.
      final regularCustomer =
      await _autoSchedulingService.getRegularCustomerDetails(
        widget.customerId,
      );

      final customer = _getCustomerData(regularCustomer);

      // Check whether auto scheduling is active.
      final scheduleId =
      await _autoSchedulingService.getActiveScheduleId(
        widget.customerId,
      );

      if (!mounted) return;

      setState(() {
        _regularCustomer = regularCustomer;
        _customerDetails = customer;
        _autoScheduleId = scheduleId;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        'Unable to load customer information: $e',
      );
    }
  }

  // GET CUSTOMER DATA FROM SUPABASE RELATION

  Map<String, dynamic> _getCustomerData(
      Map<String, dynamic> regularCustomer,
      ) {
    final customer = regularCustomer['Customer'];

    if (customer is Map) {
      return Map<String, dynamic>.from(customer);
    }

    if (customer is List && customer.isNotEmpty) {
      if (customer.first is Map) {
        return Map<String, dynamic>.from(customer.first);
      }
    }

    return {};
  }

  // FORMAT DISPLAY VALUES

  String _getValue(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Not provided';
    }

    return value.toString();
  }

  // ACTIVATE AUTO SCHEDULING

  Future<void> _activateAutoScheduling() async {
    // Ask admin to select the starting date.
    final selectedStartDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
      helpText: 'Select Auto Scheduling Start Date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryIndigo,
              onPrimary: Colors.white,
              onSurface: primaryIndigo,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedStartDate == null || !mounted) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // Use the updated service method.
      // Only customerId and startDate are required.
      final result = await _autoSchedulingService.activateSchedule(
        customerId: widget.customerId,
        startDate: selectedStartDate,
      );

      if (!mounted) return;

      setState(() {
        _autoScheduleId = result.scheduleId;
        _isProcessing = false;
      });

      // Refresh the page to get latest update
      ref.invalidate(bookingProvider);

      _showMessage(
        'Auto scheduling activated successfully! '
            '${result.bookingCount} bookings created. '
            'Schedule ID: ${result.scheduleId}',
      );
    } on AutoScheduleConflictException catch (e) {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      _showConflictDialog(e);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      _showMessage(
        'Unable to activate auto scheduling: $e',
      );
    }
  }

  // DISPLAY BOOKING CONFLICTS

  void _showConflictDialog(
      AutoScheduleConflictException exception,
      ) {
    final conflicts = exception.conflicts;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Booking Conflicts Found'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Auto scheduling cannot be activated because '
                        'some generated bookings overlap with existing '
                        'bookings for this customer.',
                  ),
                  const SizedBox(height: 16),
                  ...conflicts.map((conflict) {
                    final date =
                        '${conflict.date.day.toString().padLeft(2, '0')}/'
                        '${conflict.date.month.toString().padLeft(2, '0')}/'
                        '${conflict.date.year}';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date: $date',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Existing time: '
                                  '${conflict.existingServiceTime}',
                            ),
                            Text(
                              'Requested time: '
                                  '${conflict.requestedServiceTime}',
                            ),
                            Text(
                              'Booking ID: '
                                  '${conflict.existingBookingId}',
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // DEACTIVATE AUTO SCHEDULING

  Future<void> _deactivateAutoScheduling() async {
    final scheduleId = _autoScheduleId;

    if (scheduleId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Deactivate Auto Scheduling'),
          content: const Text(
            'Are you sure you want to deactivate auto scheduling? '
                'All future bookings generated by this schedule will '
                'be deleted. Past bookings will remain.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryIndigo,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Deactivate'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final deletedCount =
      await _autoSchedulingService.deactivateSchedule(scheduleId,);

      if (!mounted) return;

      setState(() {
        _autoScheduleId = null;
        _isProcessing = false;
      });

      // Refresh the page to get the latest update
      ref.invalidate(bookingProvider);

      _showMessage(
        'Auto scheduling deactivated successfully. '
            '$deletedCount future bookings deleted.',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      _showMessage(
        'Unable to deactivate auto scheduling: $e',
      );
    }
  }

  // SHOW MESSAGE


  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // CUSTOMER DETAIL TILE
  Widget _buildDetailTile({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: primaryIndigo,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: primaryIndigo,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BUILD CUSTOMER DETAILS CARD


  Widget _buildCustomerDetailsCard() {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            _buildDetailTile(
              label: 'Customer ID',
              value: widget.customerId.toString(),
              icon: Icons.badge_outlined,
            ),

            const Divider(),

            _buildDetailTile(
              label: 'Customer Name',
              value: _getValue(
                _customerDetails['Customer_Name'],
              ),
              icon: Icons.person_outline,
            ),

            const Divider(),

            _buildDetailTile(
              label: 'Customer Address',
              value: _getValue(
                _customerDetails['Customer_Address'],
              ),
              icon: Icons.location_on_outlined,
            ),

            const Divider(),

            _buildDetailTile(
              label: 'Service Frequency',
              value: _getValue(
                _regularCustomer['Service_Frequency'],
              ),
              icon: Icons.repeat,
            ),

            const Divider(),

            _buildDetailTile(
              label: 'Preferred Day',
              value: _getValue(
                _regularCustomer['Preferred_Day'],
              ),
              icon: Icons.calendar_today,
            ),

            const Divider(),

            _buildDetailTile(
              label: 'Preferred Time',
              value: _getValue(
                _regularCustomer['Preferred_Time'],
              ),
              icon: Icons.access_time,
            ),

            const Divider(),

            _buildDetailTile(
              label: 'Special Request',
              value: _getValue(
                _regularCustomer['Special_Request'],
              ),
              icon: Icons.note_alt_outlined,
            ),

            const Divider(),

            _buildDetailTile(
              label: 'Default Price',
              value: _regularCustomer['Default_Price'] == null
                  ? 'Not provided'
                  : 'RM ${_regularCustomer['Default_Price']}',
              icon: Icons.payments_outlined,
            ),
          ],
        ),
      ),
    );
  }

  // BUILD AUTO SCHEDULING STATUS


  Widget _buildScheduleStatus() {
    final isActive = _autoScheduleId != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.shade50
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isActive
                ? Icons.check_circle
                : Icons.info_outline,
            color: isActive
                ? Colors.green.shade700
                : Colors.grey.shade700,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isActive
                      ? 'Auto Scheduling Active'
                      : 'Auto Scheduling Inactive',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isActive
                        ? Colors.green.shade700
                        : Colors.grey.shade800,
                  ),
                ),
                if (isActive) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Schedule ID: $_autoScheduleId',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BUILD ACTION BUTTON


  Widget _buildActionButton() {
    final isActive = _autoScheduleId != null;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: isActive
              ? primaryIndigo
              : secondaryYellow,
          foregroundColor: isActive
              ? Colors.white
              : primaryIndigo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _isProcessing
            ? null
            : isActive
            ? _deactivateAutoScheduling
            : _activateAutoScheduling,
        icon: _isProcessing
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Icon(
          isActive
              ? Icons.pause_circle_outline
              : Icons.play_circle_outline,
        ),
        label: Text(
          _isProcessing
              ? 'Please wait...'
              : isActive
              ? 'Deactivate Auto Scheduling'
              : 'Activate Auto Scheduling',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // MAIN BUILD


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryIndigo,
        foregroundColor: Colors.white,
        title: const Text('Auto Scheduling'),
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryIndigo,
        ),
      )
          : _regularCustomer.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load regular customer details.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadScreenData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Regular Customer Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryIndigo,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'View customer information and manage '
                  'automatic service scheduling.',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            _buildCustomerDetailsCard(),

            const SizedBox(height: 24),

            _buildScheduleStatus(),

            const SizedBox(height: 24),

            _buildActionButton(),
          ],
        ),
      ),
    );
  }
}
