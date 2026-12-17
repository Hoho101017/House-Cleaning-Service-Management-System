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
    String? description, // Custom description for Others.
    File? receipt,
  }) async {
    // Check the current Supabase login session.
    final user = _client.auth.currentUser;
    print('Current Supabase User: ${user?.id}');

    // Store the uploaded image path.
    String? path;
    bool imageUploaded = false;

    // Track the current saving step.
    String currentStep = 'Starting save process';

    try {
      // STEP 1: Upload receipt image if selected.
      if (receipt != null) {
        currentStep = 'Uploading receipt image';
        print('STEP 1: Starting receipt upload');

        // Determine the image format.
        final name = receipt.path.toLowerCase();
        final isPng = name.endsWith('.png');
        final ext = isPng ? 'png' : 'jpg';

        // Generate a unique file path.
        final uid = user?.id ?? 'anonymous';
        path = '$uid/${DateTime.now().millisecondsSinceEpoch}.$ext';

        // Upload the image to Supabase Storage.
        await _client.storage.from(_bucket).upload(
          path,
          receipt,
          fileOptions: FileOptions(
            contentType: isPng ? 'image/png' : 'image/jpeg',
            upsert: false,
          ),
        );

        imageUploaded = true;
        print('STEP 2: Receipt uploaded successfully');
        print('Receipt path: $path');
      } else {
        print('No receipt selected');
      }

      // STEP 2: Insert expense into Supabase Database.
      currentStep = 'Inserting expense into database';
      print('STEP 3: Starting database insert');


      await _client.from(_table).insert({
        // Save the basic expense information.
        ExpenseColumns.entryMethod: method.dbValue,
        ExpenseColumns.date: _day(date),
        ExpenseColumns.type: type.dbValue,
        ExpenseColumns.amount: double.parse(amount.toStringAsFixed(2)),

        // Save receipt number if provided.
        ExpenseColumns.receiptNum:
        (receiptNumber == null || receiptNumber.trim().isEmpty)
            ? null
            : receiptNumber.trim(),

        // Save custom description for Others.
        ExpenseColumns.description:
        (description == null || description.trim().isEmpty)
            ? null
            : description.trim(),

        // Save uploaded receipt image path.
        ExpenseColumns.receiptImage: path,
      });


      // Confirm successful database insertion.
      print('STEP 4: Database insert successful');
      print('Expense saved successfully!');

    } catch (e, stackTrace) {
      // Display the exact step and error.
      print('SAVE EXPENSE FAILED AT: $currentStep');
      print('SAVE EXPENSE ERROR: $e');
      print('STACK TRACE: $stackTrace');

      // Remove the image if the database insert failed.
      if (imageUploaded && path != null) {
        try {
          await _client.storage.from(_bucket).remove([path]);
        } catch (cleanupError) {
          print('IMAGE CLEANUP ERROR: $cleanupError');
        }
      }

      // Return the original error to the calling page.
      rethrow;
    }
  }

  // Update an existing expense record in Supabase.
  Future<void> update({
    required String id,
    required ExpenseType type,
    required double amount,
    required DateTime date,
    required EntryMethod method,
    String? receiptNumber,
    String? description,
    String? receiptImagePath,
  }) async {
    // Convert the String ID into an integer because Expenses_ID is bigint.
    final expenseId = int.parse(id);

    // Update the existing expense record.
    await _client.from(_table).update({
      ExpenseColumns.entryMethod: method.dbValue,
      ExpenseColumns.date: _day(date),
      ExpenseColumns.type: type.dbValue,
      ExpenseColumns.amount: amount,

      // Save receipt number if provided.
      ExpenseColumns.receiptNum:
      (receiptNumber == null || receiptNumber.trim().isEmpty)
          ? null
          : receiptNumber.trim(),

      // Save description for Others category.
      ExpenseColumns.description:
      (description == null || description.trim().isEmpty)
          ? null
          : description.trim(),

      // Keep the existing receipt image path.
      ExpenseColumns.receiptImage: receiptImagePath,
    }).eq(ExpenseColumns.id, expenseId);
  }
  // Delete an expense record from Supabase.
  Future<void> delete(String id) async {
    // Convert the String ID into an integer.
    final expenseId = int.parse(id);

    // Find the existing expense before deleting it.
    final row = await _client
        .from(_table)
        .select(ExpenseColumns.receiptImage)
        .eq(ExpenseColumns.id, expenseId)
        .maybeSingle();

    // Get the stored receipt image path.
    final receiptPath = row?[ExpenseColumns.receiptImage] as String?;

    // Delete the expense record from the database.
    await _client
        .from(_table)
        .delete()
        .eq(ExpenseColumns.id, expenseId);

    // Remove the receipt image from Supabase Storage if it exists.
    if (receiptPath != null && receiptPath.isNotEmpty) {
      try {
        await _client.storage.from(_bucket).remove([receiptPath]);
      } catch (e) {
        // The database record is already deleted.
        // Log the image deletion error for debugging.
        print('Receipt image deletion failed: $e');
      }
    }
  }

  /// Temporary link (1 hour) so the admin can view a stored receipt.
  Future<String> receiptUrl(String path) =>
      _client.storage.from(_bucket).createSignedUrl(path, 3600);
}
