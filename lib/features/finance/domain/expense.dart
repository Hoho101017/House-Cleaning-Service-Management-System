
import 'expense_columns.dart';
import 'expense_type.dart';

// Represents one expense record from Supabase.
class Expense {
  const Expense({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.entryMethod,
    this.receiptNumber,
    this.receiptImagePath,
    this.description,
  });

  // Basic expense information.
  final String id;
  final ExpenseType type;
  final double amount;
  final DateTime date;
  final EntryMethod entryMethod;

  // Optional receipt information.
  final String? receiptNumber;

  // Path inside the private receipts storage bucket.
  final String? receiptImagePath;

  // Custom description, mainly used when category is Others.
  final String? description;

  // Convert a Supabase database row into an Expense object.
  factory Expense.fromMap(Map<String, dynamic> m) {
    // Read and validate the expense category.
    final typeValue = m[ExpenseColumns.type] as String?;
    final expenseType = ExpenseType.fromDb(typeValue);

    if (expenseType == null) {
      throw FormatException(
        'Unknown expense type from database: $typeValue',
      );
    }

    return Expense(
      // Read basic expense information.
      id: m[ExpenseColumns.id].toString(),
      type: expenseType,
      amount: (m[ExpenseColumns.amount] as num).toDouble(),
      date: DateTime.parse(m[ExpenseColumns.date] as String),

      // Read the entry method.
      entryMethod: EntryMethod.fromDb(
        m[ExpenseColumns.entryMethod] as String?,
      ),

      // Read optional receipt information.
      receiptNumber: m[ExpenseColumns.receiptNum] as String?,
      receiptImagePath: m[ExpenseColumns.receiptImage] as String?,

      // Read custom expense description.
      description: m[ExpenseColumns.description] as String?,
    );
  }
}

