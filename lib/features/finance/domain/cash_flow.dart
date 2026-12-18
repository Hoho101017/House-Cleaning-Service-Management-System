import 'expense_type.dart';

class IncomeRow {
  const IncomeRow({
    required this.paymentId,
    required this.date,
    required this.amount,
  });
  final int paymentId;
  final DateTime date;
  final double amount;
}

class ExpenseRow {
  const ExpenseRow({
    required this.date,
    required this.typeLabel,
    required this.amount,
    this.receiptNumber,
  });
  final DateTime date;
  final String typeLabel;
  final double amount;
  final String? receiptNumber;
}

class SalaryRow {
  const SalaryRow({
    required this.month,
    required this.workerId,
    required this.jobs,
    required this.total,
  });
  final int month; // 1-12
  final int workerId;
  final int jobs;
  final double total;
}

/// Totals for ONE month.
class MonthTotals {
  double income = 0;
  double businessExpenses = 0;
  double salary = 0;
  final Map<ExpenseType, double> byType = {};
  bool hasRecords = false;

  double get expenses => businessExpenses + salary;

  /// Net cash flow = total income - total expenses (FR-14).
  double get net => income - expenses;
}

/// Everything for one calendar year (12 months) + the raw rows (for export).
class YearData {
  YearData({
    required this.year,
    required this.months,
    required this.income,
    required this.expenses,
    required this.salaries,
  });

  final int year;
  final List<MonthTotals> months; // index 0 = January
  final List<IncomeRow> income;
  final List<ExpenseRow> expenses;
  final List<SalaryRow> salaries;

  /// All 12 months added together (used by the Annual view).
  MonthTotals get yearTotals {
    final t = MonthTotals();
    for (final m in months) {
      t.income += m.income;
      t.businessExpenses += m.businessExpenses;
      t.salary += m.salary;
      m.byType.forEach((k, v) => t.byType[k] = (t.byType[k] ?? 0) + v);
      if (m.hasRecords) t.hasRecords = true;
    }
    return t;
  }

  double get annualIncome => months.fold(0.0, (s, m) => s + m.income);
  double get annualExpenses => months.fold(0.0, (s, m) => s + m.expenses);
  double get annualNet => annualIncome - annualExpenses;

  /// Months (0-11) that have at least one record.
  List<int> get activeMonths => [
    for (var i = 0; i < 12; i++)
      if (months[i].hasRecords) i,
  ];

  int? get bestMonth => _pick((a, b) => a > b);
  int? get worstMonth => _pick((a, b) => a < b);

  int? _pick(bool Function(double, double) better) {
    int? best;
    for (final i in activeMonths) {
      if (best == null || better(months[i].net, months[best].net)) best = i;
    }
    return best;
  }

  double get averageNet =>
      activeMonths.isEmpty ? 0 : annualNet / activeMonths.length;
}
