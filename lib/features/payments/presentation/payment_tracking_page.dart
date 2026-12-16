import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/payment_repository.dart';
import '../providers/payment_provider.dart';

String _fmt(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String? _orNull(String s) => s.trim().isEmpty ? null : s.trim();

class PaymentTrackingPage extends ConsumerStatefulWidget {
  const PaymentTrackingPage({super.key});

  @override
  ConsumerState<PaymentTrackingPage> createState() =>
      _PaymentTrackingPageState();
}

class _PaymentTrackingPageState extends ConsumerState<PaymentTrackingPage> {
  final _dateCtrl = TextEditingController();
  final _customerCtrl = TextEditingController();
  final _bookingCtrl = TextEditingController();
  DateTime? _selectedDate;

  PaymentNotifier get _notifier => ref.read(paymentProvider.notifier);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _notifier.search());
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _customerCtrl.dispose();
    _bookingCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2022),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _dateCtrl.text = _fmt(picked);
    }
  }

  Future<void> _confirmChange(PaymentRecord r) async {
    final markingPaid = !r.isPaid;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(markingPaid ? 'Mark as paid?' : 'Mark as unpaid?'),
        content: Text('${r.customerName} • RM ${r.amount.toStringAsFixed(2)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    if (markingPaid) {
      await _notifier.markPaid(r);
    } else {
      await _notifier.markUnpaid(r);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(markingPaid ? 'Marked as paid' : 'Marked as unpaid'),
      ),
    );
  }

  Widget _searchRow({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required VoidCallback onSearch,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              readOnly: readOnly,
              onTap: onTap,
              decoration: InputDecoration(
                labelText: label,
                prefixIcon: Icon(icon),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Search by $label',
            icon: const Icon(Icons.search),
            onPressed: onSearch,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Tracking')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _searchRow(
                  controller: _dateCtrl,
                  label: 'Service date',
                  icon: Icons.calendar_today,
                  readOnly: true,
                  onTap: _pickDate,
                  onSearch: () => _notifier.search(date: _selectedDate),
                ),
                _searchRow(
                  controller: _customerCtrl,
                  label: 'Customer name',
                  icon: Icons.person_outline,
                  onSearch: () => _notifier.search(
                    customerName: _orNull(_customerCtrl.text),
                  ),
                ),
                _searchRow(
                  controller: _bookingCtrl,
                  label: 'Booking ID',
                  icon: Icons.tag,
                  onSearch: () =>
                      _notifier.search(bookingId: _orNull(_bookingCtrl.text)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: _buildResults(state)),
        ],
      ),
    );
  }

  Widget _buildResults(PaymentState state) {
    if (state.loading) return const Center(child: CircularProgressIndicator());
    if (state.error != null) return Center(child: Text(state.error!));
    if (state.results.isEmpty) {
      return const Center(child: Text('No payments found'));
    }

    final unpaid = state.results.where((r) => !r.isPaid).toList()
      ..sort((a, b) => b.serviceDate.compareTo(a.serviceDate));

    final paid = state.results.where((r) => r.isPaid).toList()
      ..sort((a, b) => b.serviceDate.compareTo(a.serviceDate));

    return ListView(
      children: [
        if (unpaid.isNotEmpty) ...[
          _groupHeading('Unpaid'),
          ...unpaid.map(_buildPaymentTile),
        ],
        if (paid.isNotEmpty) ...[
          _groupHeading('Paid'),
          ...paid.map(_buildPaymentTile),
        ],
      ],
    );
  }

  Widget _groupHeading(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPaymentTile(PaymentRecord r) {
    return ListTile(
      tileColor: (r.isPaid ? Colors.green : Colors.red).withValues(
        alpha: 0.08,
      ),
      title: Text(r.customerName),
      subtitle: Text(
        'Booking ${r.bookingId} • ${_fmt(r.serviceDate)} • '
        'RM ${r.amount.toStringAsFixed(2)}',
      ),
      trailing: Chip(
        label: Text(r.isPaid ? 'Paid' : 'Unpaid'),
        avatar: Icon(r.isPaid ? Icons.check_circle : Icons.cancel, size: 18),
      ),
      onTap: () => _confirmChange(r),
    );
  }
}
