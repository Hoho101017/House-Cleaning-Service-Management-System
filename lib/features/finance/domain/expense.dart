import 'expense_columns.dart';
import 'expense_type.dart';

/// One row of BUSINESS_EXPENSES.
class Expense {
  const Expense({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.entryMethod,
    this.receiptNumber,
    this.receiptImagePath,
  });

  final String id;
  final ExpenseType type;
  final double amount;
  final DateTime date;
  final EntryMethod entryMethod;
  final String? receiptNumber;

  /// Path inside the private `receipts` storage bucket (not a URL).
  final String? receiptImagePath;

  factory Expense.fromMap(Map<String, dynamic> m) {
    return Expense(
      id: m[ExpenseColumns.id] as String,
      type: ExpenseType.fromDb(m[ExpenseColumns.type] as String?) ??
          ExpenseType.salary,
      amount: (m[ExpenseColumns.amount] as num).toDouble(),
      date: DateTime.parse(m[ExpenseColumns.date] as String),
      entryMethod: EntryMethod.fromDb(m[ExpenseColumns.entryMethod] as String?),
      receiptNumber: m[ExpenseColumns.receiptNum] as String?,
      receiptImagePath: m[ExpenseColumns.receiptImage] as String?,
    );
  }
}
