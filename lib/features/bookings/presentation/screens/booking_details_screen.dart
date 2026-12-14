
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/booking.dart';
import '../../providers/booking_provider.dart';
import '../../data/booking_repository.dart';
import 'create_booking_screen.dart';

class BookingDetailsScreen extends ConsumerStatefulWidget {
  final Booking booking;

  const BookingDetailsScreen({
    super.key,
    required this.booking,
  });

  @override
  ConsumerState<BookingDetailsScreen> createState() =>
      _BookingDetailsScreenState();
}

class _BookingDetailsScreenState
    extends ConsumerState<BookingDetailsScreen> {
  static const Color primaryIndigo = Color(0xFF1A237E);
  static const Color secondaryYellow = Color(0xFFFBC02D);

  late final TextEditingController notesController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    notesController = TextEditingController(
      text: widget.booking.additionalNotes ?? '',
    );
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FC),

      appBar: AppBar(
        backgroundColor: primaryIndigo,
        foregroundColor: Colors.white,
        title: const Text('Booking Details'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Booking ID Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryIndigo,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BOOKING ID',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '#${booking.bookingId}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: secondaryYellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getSessionLabel(booking.serviceTime),
                    style: const TextStyle(
                      color: primaryIndigo,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Customer Information
          _sectionTitle('Customer Information'),

          _detailCard([
            _detailRow(
              'Customer',
              booking.customerName.isEmpty
                  ? 'Unknown'
                  : booking.customerName,
            ),
            _detailRow(
              'Phone',
              booking.customerPhone.isEmpty
                  ? '-'
                  : booking.customerPhone,
            ),
            _detailRow(
              'Address',
              booking.serviceAddress,
            ),
          ]),

          const SizedBox(height: 20),

          // Booking Information
          _sectionTitle('Booking Information'),

          _detailCard([
            _detailRow(
              'Date',
              _formatDate(booking.serviceDate),
            ),
            _detailRow(
              'Service Time',
              booking.serviceTime,
            ),
            _detailRow(
              'Service Price',
              'RM ${booking.servicePrice.toStringAsFixed(2)}',
            ),

            _detailRow(
              'Payment Status',
              booking.paymentStatus,
            ),
            _detailRow(
              'Assigned Worker',
              booking.workerName ?? 'Not assigned',
            ),
          ]),

          const SizedBox(height: 20),

          // Additional Notes
          _sectionTitle('Additional Notes'),

          TextField(
            controller: notesController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Enter additional booking notes...',
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: isSaving ? null : _saveNotes,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Notes'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryIndigo,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
            ),
          ),

          const SizedBox(height: 24),

          // Edit Booking
          OutlinedButton.icon(
            onPressed: _editBooking,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Booking'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryIndigo,
              minimumSize: const Size(double.infinity, 48),
            ),
          ),

          const SizedBox(height: 12),

          // Assign / Change Worker
          OutlinedButton.icon(
            onPressed: _changeWorker,
            icon: const Icon(Icons.engineering_outlined),
            label: const Text('Assign / Change Worker'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryIndigo,
              minimumSize: const Size(double.infinity, 48),
            ),
          ),

          const SizedBox(height: 12),

          // Cancel Booking
          TextButton.icon(
            onPressed: _cancelBooking,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
            label: const Text(
              'Cancel Booking',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // Get session label from service time
  String _getSessionLabel(String serviceTime) {
    final parts = serviceTime.split('-');
    final startTime = parts[0].split(':');
    final startHour = int.parse(startTime[0]);

    if (startHour < 12) {
      return 'Morning Session';
    }
    return 'Afternoon Session';
  }

  // Section title
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: primaryIndigo,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Detail card
  Widget _detailCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(children: children),
    );
  }

  // Detail row
  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Format date
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  // Save additional notes
  Future<void> _saveNotes() async {
    setState(() => isSaving = true);

    try {
      await ref
          .read(bookingRepositoryProvider)
          .updateBookingNotes(
        bookingId: widget.booking.bookingId,
        notes: notesController.text.trim(),
      );

      ref.invalidate(bookingProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notes updated successfully!'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update notes: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // Navigate to Edit Booking Screen
  Future<void> _editBooking() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditBookingScreen(
          booking: widget.booking,
        ),
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  // Assign or change worker
  // Assign or change worker
  Future<void> _changeWorker() async {
    try {
      // Step 1: Retrieve all workers.
      final repository = ref.read(bookingRepositoryProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checking worker availability...'),
          duration: Duration(seconds: 2),
        ),
      );

      final allWorkers = await repository.getWorkers();

      // Step 2: Filter workers based on availability.
      final List<Map<String, dynamic>> availableWorkers = [];

      for (final worker in allWorkers) {
        final workerId = (worker['Worker_ID'] as num).toInt();

        final available = await repository.isWorkerAvailable(
          workerId: workerId,
          serviceDate: widget.booking.serviceDate,
          serviceTime: widget.booking.serviceTime,

          /*ensures that the current booking
          does not make its own assigned worker appear unavailable.*/
          excludeBookingId: widget.booking.bookingId,
        );

        if (available) {
          availableWorkers.add(worker);
        }
      }

      if (!mounted) return;

      // Step 3: Check whether any workers are available.
      if (availableWorkers.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No workers are available for this booking time.',
            ),
          ),
        );
        return;
      }

      // Step 4: Set the currently assigned worker as default.
      int? selectedWorker = widget.booking.workerId;

      // If the existing worker is no longer available,
      // clear the selection.
      if (selectedWorker != null &&
          !availableWorkers.any(
                (worker) =>
            (worker['Worker_ID'] as num).toInt() ==
                selectedWorker,
          )) {
        selectedWorker = null;
      }

      // Step 5: Display only available workers.
      final chosenWorker = await showDialog<int>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Assign Worker'),

                content: DropdownButtonFormField<int>(
                  initialValue: selectedWorker,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select Available Worker',
                    border: OutlineInputBorder(),
                  ),

                  items: availableWorkers.map((worker) {
                    return DropdownMenuItem<int>(
                      value: (worker['Worker_ID'] as num).toInt(),
                      child: Text(
                        worker['Worker_Name']?.toString() ??
                            'Unnamed Worker',
                      ),
                    );
                  }).toList(),

                  onChanged: (value) {
                    setDialogState(() {
                      selectedWorker = value;
                    });
                  },
                ),

                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Cancel'),
                  ),

                  ElevatedButton(
                    onPressed: selectedWorker == null
                        ? null
                        : () {
                      Navigator.pop(
                        dialogContext,
                        selectedWorker,
                      );
                    },
                    child: const Text('Save'),
                  ),
                ],
              );
            },
          );
        },
      );

      // Step 6: If cancelled, do nothing.
      if (chosenWorker == null) return;

      // No change in worker.
      if (chosenWorker == widget.booking.workerId) return;

      // Step 7: Calculate assignment hours.
      final assignmentHours =
      repository.calculateAssignmentHours(
        widget.booking.serviceTime,
      );

      // Step 8: Assign the selected worker.
      await repository.assignWorker(
        bookingId: widget.booking.bookingId,
        workerId: chosenWorker,
        serviceDate: widget.booking.serviceDate,
        serviceTime: widget.booking.serviceTime,
        assignmentHours: assignmentHours,
      );

      // Step 9: Refresh booking and worker data.
      ref.invalidate(bookingProvider);
      ref.invalidate(workerProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Worker assignment updated!'),
        ),
      );

      // Return to the previous screen to refresh booking details.
      Navigator.pop(context, true);

    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to assign worker: $error'),
        ),
      );
    }
  }

  // Cancel booking
  Future<void> _cancelBooking() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking?'),

        content: const Text(
          'Are you sure you want to cancel this booking? '
              'This action will delete the booking record.',
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Booking'),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Cancel Booking',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref
          .read(bookingRepositoryProvider)
          .cancelBooking(widget.booking.bookingId);

      ref.invalidate(bookingProvider);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to cancel booking: $error'),
        ),
      );
    }
  }
}
