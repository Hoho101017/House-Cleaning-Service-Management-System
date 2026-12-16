import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/expense.dart';
import '../../domain/expense_type.dart';
import '../providers/expense_providers.dart';

/// Bottom sheet with one expense's details + its stored receipt image.
void showExpenseDetails(BuildContext context, Expense expense) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DetailsSheet(expense: expense),
  );
}

class _DetailsSheet extends ConsumerWidget {
  const _DetailsSheet({required this.expense});

  final Expense expense;

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(label, style: const TextStyle(color: Color(0xFF757B91))),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = expense.receiptImagePath;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(expense.type.icon, color: const Color(0xFF1A237E)),
                const SizedBox(width: 10),
                Text(
                  expense.type.label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _row('Amount', 'RM ${NumberFormat('#,##0.00').format(expense.amount)}'),
            _row('Date', DateFormat('d MMMM yyyy').format(expense.date)),
            _row(
              'Entered by',
              expense.entryMethod == EntryMethod.aiScan
                  ? 'AI receipt scan'
                  : 'Manual entry',
            ),
            if (expense.receiptNumber != null)
              _row('Receipt no.', expense.receiptNumber!),
            if (path != null) ...[
              const SizedBox(height: 12),
              FutureBuilder<String>(
                future: ref.read(expenseRepositoryProvider).receiptUrl(path),
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const SizedBox(
                      height: 120,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snap.hasError || snap.data == null) {
                    return const Text('Receipt image could not be loaded.');
                  }
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      snap.data!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          const Text('Receipt image could not be loaded.'),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
