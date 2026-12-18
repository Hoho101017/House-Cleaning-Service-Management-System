import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/cash_flow.dart';
import '../domain/cash_flow_columns.dart';
import '../domain/expense_columns.dart';
import '../domain/expense_type.dart';

typedef _Row = Map<String, dynamic>;

/// Reads income, expenses and salaries for a whole year, then totals them
/// per month in the app (fine for a small business' data volume).
class CashFlowRepository {
  CashFlowRepository(this._client);

  final SupabaseClient _client;

  Future<YearData> fetchYear(int year) async {
    final start = '$year-01-01';
    final end = '${year + 1}-01-01';

    final income = await _income(start, end);
    final expenses = await _expenses(start, end);
    final salaries = await _salaries(year);

    final months = List.generate(12, (_) => MonthTotals());

    for (final r in income) {
      final m = months[r.date.month - 1];
      m.income += r.amount;
      m.hasRecords = true;
    }
    for (final r in expenses.rows) {
      final m = months[r.date.month - 1];
      m.businessExpenses += r.amount;
      m.hasRecords = true;
    }
    for (final e in expenses.typed) {
      final m = months[e.date.month - 1];
      if (e.type != null) {
        m.byType[e.type!] = (m.byType[e.type!] ?? 0) + e.amount;
      }
    }
    for (final s in salaries) {
      if (s.month < 1 || s.month > 12) continue;
      final m = months[s.month - 1];
      m.salary += s.total;
      m.hasRecords = true;
    }

    return YearData(
      year: year,
      months: months,
      income: income,
      expenses: expenses.rows,
      salaries: salaries,
    );
  }

  // ---------------------------------------------------------------
  // Supabase returns at most 1000 rows per request -> read page by page.
  // ---------------------------------------------------------------
  Future<List<_Row>> _paged(
      Future<List<_Row>> Function(int from, int to) page,
      ) async {
    const step = 1000;
    final out = <_Row>[];
    var from = 0;
    while (true) {
      final rows = await page(from, from + step - 1);
      out.addAll(rows);
      if (rows.length < step) break;
      from += step;
    }
    return out;
  }

  // ---------------- income ----------------
  Future<List<IncomeRow>> _income(String start, String end) async {
    const c = CashFlowColumns.paymentId;
    final payments = await _paged(
          (from, to) => _client
          .from(CashFlowColumns.paymentTable)
          .select('${CashFlowColumns.paymentId}, ${CashFlowColumns.paymentDate}')
          .eq(CashFlowColumns.paymentStatus, CashFlowColumns.paidValue)
          .gte(CashFlowColumns.paymentDate, start)
          .lt(CashFlowColumns.paymentDate, end)
          .order(c)
          .range(from, to),
    );
    if (payments.isEmpty) return [];

    final dateById = <int, DateTime>{
      for (final p in payments)
        (p[CashFlowColumns.paymentId] as num).toInt():
        DateTime.parse(p[CashFlowColumns.paymentDate] as String),
    };
    final ids = dateById.keys.toList();

    final rows = <IncomeRow>[];
    for (var i = 0; i < ids.length; i += 150) {
      final chunk = ids.sublist(i, min(i + 150, ids.length));
      final bookings = await _client
          .from(CashFlowColumns.bookingTable)
          .select(
        '${CashFlowColumns.bookingPaymentId}, ${CashFlowColumns.servicePrice}',
      )
          .inFilter(CashFlowColumns.bookingPaymentId, chunk);

      for (final b in bookings) {
        final pid = (b[CashFlowColumns.bookingPaymentId] as num).toInt();
        final price = (b[CashFlowColumns.servicePrice] as num?)?.toDouble() ?? 0;
        final date = dateById[pid];
        if (date == null) continue;
        rows.add(IncomeRow(paymentId: pid, date: date, amount: price));
      }
    }
    return rows;
  }

  // ---------------- business expenses ----------------
  Future<({List<ExpenseRow> rows, List<_TypedExpense> typed})> _expenses(
      String start,
      String end,
      ) async {
    final data = await _paged(
          (from, to) => _client
          .from(ExpenseColumns.table)
          .select(
        '${ExpenseColumns.id}, ${ExpenseColumns.date}, ${ExpenseColumns.type}, '
            '${ExpenseColumns.amount}, ${ExpenseColumns.receiptNum}',
      )
          .gte(ExpenseColumns.date, start)
          .lt(ExpenseColumns.date, end)
          .order(ExpenseColumns.id)
          .range(from, to),
    );

    final rows = <ExpenseRow>[];
    final typed = <_TypedExpense>[];
    for (final r in data) {
      final date = DateTime.parse(r[ExpenseColumns.date] as String);
      final amount = (r[ExpenseColumns.amount] as num).toDouble();
      final rawType = r[ExpenseColumns.type] as String?;
      final type = ExpenseType.fromDb(rawType); // your team's ExpenseType
      rows.add(
        ExpenseRow(
          date: date,
          typeLabel: type?.label ?? rawType ?? 'Others',
          amount: amount,
          receiptNumber: r[ExpenseColumns.receiptNum] as String?,
        ),
      );
      typed.add(_TypedExpense(date, type, amount));
    }
    return (rows: rows, typed: typed);
  }

  // ---------------- salaries ----------------
  Future<List<SalaryRow>> _salaries(int year) async {
    final data = await _paged(
          (from, to) => _client
          .from(CashFlowColumns.salaryTable)
          .select(
        '${CashFlowColumns.salaryId}, ${CashFlowColumns.salaryWorker}, '
            '${CashFlowColumns.salaryJobs}, ${CashFlowColumns.salaryTotal}, '
            '${CashFlowColumns.salaryMonth}',
      )
          .eq(CashFlowColumns.salaryYear, year)
          .order(CashFlowColumns.salaryId)
          .range(from, to),
    );

    return [
      for (final r in data)
        SalaryRow(
          month: int.tryParse('${r[CashFlowColumns.salaryMonth]}') ?? 0,
          workerId: (r[CashFlowColumns.salaryWorker] as num).toInt(),
          jobs: (r[CashFlowColumns.salaryJobs] as num?)?.toInt() ?? 0,
          total: (r[CashFlowColumns.salaryTotal] as num?)?.toDouble() ?? 0,
        ),
    ];
  }
}

class _TypedExpense {
  const _TypedExpense(this.date, this.type, this.amount);
  final DateTime date;
  final ExpenseType? type;
  final double amount;
}
