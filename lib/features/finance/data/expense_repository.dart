import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/expense.dart';
import '../domain/expense_columns.dart';
import '../domain/expense_type.dart';

/// Talks to Supabase: table `business_expenses` + private bucket `receipts`.
class ExpenseRepository {
  ExpenseRepository(this._client);

  final SupabaseClient _client;

  static const _table = ExpenseColumns.table;
  static const _bucket = 'receipts';

  String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// All expenses in a given month, newest first.
  Future<List<Expense>> fetchByMonth(int year, int month) async {
    final start = DateTime(year, month, 1);
    final next = DateTime(year, month + 1, 1);

    final rows = await _client
        .from(_table)
        .select()
        .gte(ExpenseColumns.date, _day(start))
        .lt(ExpenseColumns.date, _day(next))
        .order(ExpenseColumns.date, ascending: false)
        .order(ExpenseColumns.createdAt, ascending: false);

    return rows.map<Expense>((r) => Expense.fromMap(r)).toList();
  }

  /// Uploads the receipt (if any) then inserts the row.
  /// If the insert fails, the uploaded image is removed again.
  Future<void> add({
    required ExpenseType type,
    required double amount,
    required DateTime date,
    required EntryMethod method,
    String? receiptNumber,
    File? receipt,
  }) async {
    String? path;

    if (receipt != null) {
      final name = receipt.path.toLowerCase();
      final isPng = name.endsWith('.png');
      final ext = isPng ? 'png' : 'jpg';
      final uid = _client.auth.currentUser?.id ?? 'unknown';
      path = '$uid/${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _client.storage.from(_bucket).upload(
            path,
            receipt,
            fileOptions: FileOptions(
              contentType: isPng ? 'image/png' : 'image/jpeg',
              upsert: false,
            ),
          );
    }

    try {
      await _client.from(_table).insert({
        ExpenseColumns.entryMethod: method.dbValue,
        ExpenseColumns.date: _day(date),
        ExpenseColumns.type: type.dbValue,
        ExpenseColumns.amount: double.parse(amount.toStringAsFixed(2)),
        ExpenseColumns.receiptNum: (receiptNumber == null || receiptNumber.trim().isEmpty)
            ? null
            : receiptNumber.trim(),
        ExpenseColumns.receiptImage: path,
      });
    } catch (_) {
      if (path != null) {
        try {
          await _client.storage.from(_bucket).remove([path]);
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Temporary link (1 hour) so the admin can view a stored receipt.
  Future<String> receiptUrl(String path) =>
      _client.storage.from(_bucket).createSignedUrl(path, 3600);
}
