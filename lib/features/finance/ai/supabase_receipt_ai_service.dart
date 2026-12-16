import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/ai_config.dart';
import '../domain/expense_type.dart';
import 'receipt_extraction.dart';

/// Step 4-5 of FR-AI-01: OCR text -> Supabase Edge Function -> Groq -> JSON.
/// The Groq key lives ONLY in the edge function (NFR-AI-01), never in the app.
class SupabaseReceiptAiService implements ReceiptAiService {
  SupabaseReceiptAiService(this._client);

  final SupabaseClient _client;

  @override
  Future<ReceiptExtraction> extract(String ocrText) async {
    try {
      final res = await _client.functions
          .invoke(AiConfig.edgeFunctionName, body: {'text': ocrText})
          .timeout(const Duration(seconds: 20));

      final data = res.data;
      if (data is! Map) {
        throw const ReceiptAiUnavailableException('Unexpected response.');
      }

      final amountRaw = data['amount'];
      final dateRaw = data['date'];
      return ReceiptExtraction(
        type: ExpenseType.fromDb(data['expense_type'] as String?),
        amount: amountRaw is num
            ? amountRaw.toDouble()
            : double.tryParse('$amountRaw'),
        date: dateRaw is String ? DateTime.tryParse(dateRaw) : null,
        receiptNumber: data['receipt_num'] as String?,
        source: 'ai',
      );
    } on ReceiptAiUnavailableException {
      rethrow;
    } on FunctionException catch (e) {
      throw ReceiptAiUnavailableException('(${e.status})');
    } on SocketException {
      throw const ReceiptAiUnavailableException('No internet connection.');
    } catch (_) {
      throw const ReceiptAiUnavailableException();
    }
  }
}
