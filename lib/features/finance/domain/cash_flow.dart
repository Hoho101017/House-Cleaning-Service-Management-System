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

/// One line in the daily list (green = income, red = expense).
class DayEntry {
  const DayEntry({
    required this.label,
    required this.amount,
    required this.isIncome,
    this.sub,
  });
  final String label;
  final String? sub;
  final double amount;
  final bool isIncome;
}

/// All income / expense lines of one calendar day.
class DayGroup {
  DayGroup(this.date);
  final DateTime date;
  final List<DayEntry> entries = [];

  double get income =>
      entries.where((e) => e.isIncome).fold(0.0, (s, e) => s + e.amount);
  double get expense =>
      entries.where((e) => !e.isIncome).fold(0.0, (s, e) => s + e.amount);
  double get net => income - expense;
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

  /// Day-by-day list for one month (1-12), newest day first.
  /// Income lines = one per payment; expense lines = one per expense record.
  List<DayGroup> dailyGroups(int month) {
    final days = <int, DayGroup>{};
    DayGroup groupOf(DateTime d) =>
        days.putIfAbsent(d.day, () => DayGroup(DateTime(d.year, d.month, d.day)));

    // income: add up the bookings that belong to the same payment
    final perPayment = <int, Map<int, double>>{}; // day -> paymentId -> amount
    for (final r in income.where((r) => r.date.month == month)) {
      final byPay = perPayment.putIfAbsent(r.date.day, () => {});
      byPay[r.paymentId] = (byPay[r.paymentId] ?? 0) + r.amount;
      groupOf(r.date);
    }
    perPayment.forEach((day, byPay) {
      final g = days[day]!;
      byPay.forEach((pid, amount) {
        g.entries.add(
          DayEntry(
            label: 'Service payment',
            sub: 'Payment #$pid',
            amount: amount,
            isIncome: true,
          ),
        );
      });
    });

    for (final r in expenses.where((r) => r.date.month == month)) {
      final no = r.receiptNumber;
      groupOf(r.date).entries.add(
        DayEntry(
          label: r.typeLabel,
          sub: (no == null || no.trim().isEmpty) ? null : 'Receipt $no',
          amount: r.amount,
          isIncome: false,
        ),
      );
    }

    final list = days.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// The income / expense lines of ONE day (null = nothing recorded that day).
  DayGroup? dayGroup(DateTime date) {
    if (date.year != year) return null;
    for (final g in dailyGroups(date.month)) {
      if (g.date.day == date.day) return g;
    }
    return null;
  }

  /// Salary rows of one month (they have no day, only a month).
  List<SalaryRow> salariesOf(int month) =>
      salaries.where((s) => s.month == month).toList();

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
