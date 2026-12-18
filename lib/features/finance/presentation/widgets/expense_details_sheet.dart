import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:housekeeping_management_system/core/theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/expense.dart';
import '../../domain/expense_type.dart';
import '../providers/expense_providers.dart';
// Import the form used for editing an existing expense.
import '../screens/add_expense_page.dart';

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
  // Open the existing expense form in Edit Mode.
  Future<void> _editExpense(BuildContext context, WidgetRef ref) async {
    // Keep the Navigator before navigating.
    final navigator = Navigator.of(context);

    // Open AddExpensePage without closing the Details Sheet first.
    final result = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => AddExpensePage(
          method: expense.entryMethod,
          expense: expense,
        ),
      ),
    );

    // Refresh expense records after a successful update.
    if (result == true) {
      ref.invalidate(expensesProvider);

      // Close the Details Sheet after refreshing.
      navigator.pop();
    }
  }

  // Ask for confirmation before deleting an expense.
  Future<void> _deleteExpense(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Expense?'),
        content: const Text(
          'Are you sure you want to delete this expense? '
              'This action cannot be undone.',
        ),
        actions: [
          // Cancel deletion.
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),

          // Confirm deletion.
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Delete the expense and its stored receipt image.
      await ref.read(expenseRepositoryProvider).delete(expense.id);

      if (!context.mounted) return;

      // Refresh the expense records.
      ref.invalidate(expensesProvider);

      // Close the details bottom sheet.
      Navigator.pop(context);

      // Show success message.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense deleted successfully.')),
      );
    } catch (e) {
      if (!context.mounted) return;

      // Show an error if deletion fails.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete expense: $e')),
      );
    }
  }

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
            // Display the expense category and Edit/Delete actions.
            Row(
              children: [
                Icon(expense.type.icon, color: AppColors.primaryIndigo),
                const SizedBox(width: 10),

                // Expense category.
                Expanded(
                  child: Text(
                    expense.type.label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Edit existing expense.
                IconButton(
                  tooltip: 'Edit expense',
                  icon: const Icon(Icons.edit_outlined, color: AppColors.primaryIndigo),
                  onPressed: () => _editExpense(context, ref),
                ),

                // Delete existing expense.
                IconButton(
                  tooltip: 'Delete expense',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deleteExpense(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _row(
              'Amount',
              'RM ${NumberFormat('#,##0.00').format(expense.amount)}',
            ),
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
                      errorBuilder: (_, _, _) =>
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
