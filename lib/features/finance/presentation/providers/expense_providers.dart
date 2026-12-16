import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/ai_config.dart';
import '../../ai/local_receipt_parser.dart';
import '../../ai/receipt_extraction.dart';
import '../../ai/receipt_ocr_service.dart';
import '../../ai/supabase_receipt_ai_service.dart';
import '../../data/expense_repository.dart';
import '../../domain/expense.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => ExpenseRepository(Supabase.instance.client),
);

final receiptOcrServiceProvider = Provider<ReceiptOcrService>(
  (ref) => ReceiptOcrService(),
);

/// <<< THIS is the one place that decides which "AI" is used. >>>
/// Change AiConfig.useSupabaseEdgeFunction when your edge function is live.

// Check which receipt AI service is being used.
final receiptAiServiceProvider = Provider<ReceiptAiService>((ref) {
  print('AI CONFIG: ${AiConfig.useSupabaseEdgeFunction}');

  if (AiConfig.useSupabaseEdgeFunction) {
    print('AI SERVICE: SupabaseReceiptAiService');

    return SupabaseReceiptAiService(
      Supabase.instance.client,
    );
  }

  print('AI SERVICE: LocalReceiptParser');

  return LocalReceiptParser();
});


/// The month shown on the Expenses page (first day of that month).
class SelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void set(DateTime month) => state = DateTime(month.year, month.month);
}

final selectedMonthProvider =
    NotifierProvider<SelectedMonthNotifier, DateTime>(SelectedMonthNotifier.new);

final expensesProvider = FutureProvider<List<Expense>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  return ref
      .watch(expenseRepositoryProvider)
      .fetchByMonth(month.year, month.month);
});
