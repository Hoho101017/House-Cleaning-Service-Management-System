/// ONE place that says which Supabase table/columns the app uses.
/// If your table is named differently (case matters!), change ONLY this file.
///
/// Currently points at your existing table "Business_Expenses".
/// Column names below are the SRS names in lowercase – edit them to match
/// the real column names in your table (Supabase -> Table Editor).
class ExpenseColumns {
  static const table = 'Business_Expenses';

  static const id = 'expense_id';
  static const entryMethod = 'entry_method';
  static const date = 'expense_date';
  static const type = 'expense_type';
  static const amount = 'expense_amount';
  static const receiptNum = 'receipt_num';
  static const receiptImage = 'receipt_image';

  /// Used only for ordering newest first. Remove the `.order(createdAt...)`
  /// line in expense_repository.dart if your table has no such column.
  static const createdAt = 'created_at';
}
