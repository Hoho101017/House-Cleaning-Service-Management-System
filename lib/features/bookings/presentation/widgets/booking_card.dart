import 'package:material_ui/material_ui.dart';
import '../../data/booking.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  static const Color primaryIndigo = Color(0xFF1A237E);
  static const Color secondaryYellow = Color(0xFFFBC02D);

  // Determine session based on service start time
  bool get isPaid {
    return booking.paymentStatus =='Paid';
  }

  // Format service time for display
  String get formattedServiceTime {
    final parts = booking.serviceTime.split('-');

    if (parts.length != 2) {
      return booking.serviceTime;
    }

    return '${_formatTime(parts[0])} – ${_formatTime(parts[1])}';
  }

  String _formatTime(String time) {
    final parts = time.split(':');

    if (parts.length != 2) return time;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return time;

    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 5,
                height: 95,
                decoration: BoxDecoration(
                  color: isPaid ? primaryIndigo : secondaryYellow,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.customerName.isEmpty
                          ? 'Customer'
                          : booking.customerName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryIndigo,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _infoRow(
                      Icons.access_time,
                      formattedServiceTime,
                    ),

                    const SizedBox(height: 5),

                    _infoRow(
                      Icons.location_on_outlined,
                      booking.serviceAddress,
                    ),

                    const SizedBox(height: 5),

                    _infoRow(
                      Icons.person_outline,
                      booking.workerName ?? 'Worker not assigned',
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
