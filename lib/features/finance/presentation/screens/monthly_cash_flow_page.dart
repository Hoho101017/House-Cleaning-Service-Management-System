import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/report_exporter.dart';
import '../../domain/cash_flow.dart';
import '../providers/cash_flow_providers.dart';

/// FR-14 / FR-15: Monthly Cash Flow – statement, charts, annual summary,
/// PDF download and Excel export.
class MonthlyCashFlowPage extends ConsumerWidget {
  const MonthlyCashFlowPage({super.key});

  static const Color _indigo = Color(0xFF1A237E);
  static const Color _yellow = Color(0xFFFBC02D);
  static const Color _green = Color(0xFF2E7D32);
  static const Color _red = Color(0xFFC62828);
  static const Color _grey = Color(0xFF757B91);

  static const _palette = <Color>[
    Color(0xFF1A237E), Color(0xFFFBC02D), Color(0xFF26A69A), Color(0xFFEF5350),
    Color(0xFF7E57C2), Color(0xFF42A5F5), Color(0xFFFF7043), Color(0xFF66BB6A),
    Color(0xFF8D6E63), Color(0xFF78909C),
  ];

  static String rm(double v) => ReportExporter.rm(v);

  // ------------------------------------------------------------ export
  Future<void> _export(
      BuildContext context,
      YearData d,
      DateTime month,
      bool pdfFile,
      bool annual,
      ) async {
    final tag = annual ? '${month.year}' : DateFormat('yyyy-MM').format(month);
    try {
      if (pdfFile) {
        final bytes = await ReportExporter.buildStatementPdf(d, month.month, annual: annual);
        await ReportExporter.shareBytes(
          fileName: annual ? 'Annual_Cash_Flow_$tag.pdf' : 'Cash_Flow_$tag.pdf',
          bytes: bytes,
          mimeType: 'application/pdf',
        );
      } else {
        final bytes = ReportExporter.buildExcel(d, month.month, annual: annual);
        await ReportExporter.shareBytes(
          fileName: annual ? 'Annual_Financial_Records_$tag.xlsx' : 'Financial_Records_$tag.xlsx',
          bytes: bytes,
          mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The file could not be created. Please try again.'),
        ),
      );
    }
  }

  Future<void> _pickMonth(BuildContext context, WidgetRef ref) async {
    final current = ref.read(cashFlowMonthProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 1, 12, 31),
      helpText: 'Pick any day in the month',
    );
    if (picked != null) ref.read(cashFlowMonthProvider.notifier).set(picked);
  }

  // ------------------------------------------------------------ build
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(cashFlowMonthProvider);
    final annual = ref.watch(cashFlowModeProvider) == CashFlowMode.annual;
    final async = ref.watch(cashFlowYearDataProvider);
    final YearData? data = async.when(
      data: (d) => d,
      loading: () => null,
      error: (_, __) => null,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Cash Flow'),
        backgroundColor: _indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Download statement (PDF)',
            onPressed:
            data == null ? null : () => _export(context, data, month, true, annual),
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
          IconButton(
            tooltip: 'Export records (Excel)',
            onPressed:
            data == null ? null : () => _export(context, data, month, false, annual),
            icon: const Icon(Icons.table_chart_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          _ModeToggle(
            annual: annual,
            onChanged: (a) => ref
                .read(cashFlowModeProvider.notifier)
                .set(a ? CashFlowMode.annual : CashFlowMode.monthly),
          ),
          _PeriodBar(
            month: month,
            annual: annual,
            onPrev: () => ref.read(cashFlowMonthProvider.notifier).set(
              annual
                  ? DateTime(month.year - 1, month.month)
                  : DateTime(month.year, month.month - 1),
            ),
            onNext: () => ref.read(cashFlowMonthProvider.notifier).set(
              annual
                  ? DateTime(month.year + 1, month.month)
                  : DateTime(month.year, month.month + 1),
            ),
            onTap: annual ? null : () => _pickMonth(context, ref),
          ),
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) {
                debugPrint('Cash flow load error: $e');
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off, size: 48, color: _grey),
                        const SizedBox(height: 12),
                        const Text(
                          'Could not load financial records.\nCheck your internet connection and try again.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _grey),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () =>
                              ref.invalidate(cashFlowYearDataProvider),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              },
              data: (d) => RefreshIndicator(
                onRefresh: () async =>
                    ref.refresh(cashFlowYearDataProvider.future),
                child: _content(d, month, annual),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(YearData d, DateTime month, bool annual) {
    if (annual) return _annualContent(d);
    final m = d.months[month.month - 1];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (!m.hasRecords)
          const _Card(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Icon(Icons.receipt_long_outlined, size: 40, color: _grey),
                  SizedBox(height: 8),
                  Text(
                    'No financial records are available for this month.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _grey),
                  ),
                ],
              ),
            ),
          )
        else ...[
          _NetCard(net: m.net),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Total Income',
                  value: m.income,
                  color: _green,
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                  label: 'Total Expenses',
                  value: m.expenses,
                  color: _red,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatementCard(m: m),
          const SizedBox(height: 12),
          _PieCard(m: m),
        ],
        const SizedBox(height: 12),
        _BarCard(d: d, selectedMonth: month.month),
        const SizedBox(height: 12),
        _AnnualCard(d: d),
      ],
    );
  }

  /// Annual view: the whole year in one screen.
  Widget _annualContent(YearData d) {
    final y = d.yearTotals;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (!y.hasRecords)
          const _Card(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Icon(Icons.receipt_long_outlined, size: 40, color: _grey),
                  SizedBox(height: 8),
                  Text(
                    'No financial records are available for this year.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _grey),
                  ),
                ],
              ),
            ),
          )
        else ...[
          _NetCard(net: y.net, label: 'Annual Net'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Annual Income',
                  value: y.income,
                  color: _green,
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                  label: 'Annual Expenses',
                  value: y.expenses,
                  color: _red,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatementCard(m: y, title: 'Annual Cash Flow Statement'),
          const SizedBox(height: 12),
          _PieCard(m: y),
        ],
        const SizedBox(height: 12),
        _BarCard(d: d, selectedMonth: 0),
        const SizedBox(height: 12),
        _MonthTableCard(d: d),
        const SizedBox(height: 12),
        _AnnualCard(d: d),
      ],
    );
  }
}

// ======================================================= pieces

class _Card extends StatelessWidget {
  const _Card({required this.child, this.title});
  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF263238),
                ),
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class _PeriodBar extends StatelessWidget {
  const _PeriodBar({
    required this.month,
    required this.onPrev,
    required this.onNext,
    required this.onTap,
    this.annual = false,
  });
  final DateTime month;
  final bool annual;
  final VoidCallback onPrev, onNext;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(onPressed: onPrev, icon: const Icon(Icons.chevron_left)),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                annual ? '${month.year}' : DateFormat('MMMM yyyy').format(month),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          IconButton(onPressed: onNext, icon: const Icon(Icons.chevron_right)),
        ],
      ),
    );
  }
}

class _NetCard extends StatelessWidget {
  const _NetCard({required this.net, this.label = 'Net Cash Flow'});
  final double net;
  final String label;

  @override
  Widget build(BuildContext context) {
    final profit = net >= 0;
    final color = profit ? MonthlyCashFlowPage._green : MonthlyCashFlowPage._red;
    return Card(
      color: color,
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(
              profit ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: Colors.white,
              size: 36,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profit ? '$label · Profit' : '$label · Deficit',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    MonthlyCashFlowPage.rm(net),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: MonthlyCashFlowPage._grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              MonthlyCashFlowPage.rm(value),
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatementCard extends StatelessWidget {
  const _StatementCard({required this.m, this.title = 'Cash Flow Statement'});
  final MonthTotals m;
  final String title;

  Widget _row(String l, double v, {bool bold = false, Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            l,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          MonthlyCashFlowPage.rm(v),
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final lines = ReportExporter.expenseLines(m);
    return _Card(
      title: title,
      child: Column(
        children: [
          _row('Service income (paid bookings)', m.income),
          _row('Total Income', m.income, bold: true, color: MonthlyCashFlowPage._green),
          const Divider(height: 20),
          if (lines.isEmpty) _row('No expenses recorded', 0),
          for (final e in lines) _row(e.key, e.value),
          _row('Total Expenses', m.expenses, bold: true, color: MonthlyCashFlowPage._red),
          const Divider(height: 20),
          _row(
            m.net >= 0 ? 'Net Profit' : 'Net Deficit',
            m.net,
            bold: true,
            color: m.net >= 0 ? MonthlyCashFlowPage._green : MonthlyCashFlowPage._red,
          ),
        ],
      ),
    );
  }
}

class _PieCard extends StatelessWidget {
  const _PieCard({required this.m});
  final MonthTotals m;

  @override
  Widget build(BuildContext context) {
    final lines = ReportExporter.expenseLines(m);
    final total = m.expenses;
    return _Card(
      title: 'Where the money went',
      child: total <= 0
          ? const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'No expenses this month.',
            style: TextStyle(color: MonthlyCashFlowPage._grey),
          ),
        ),
      )
          : Column(
        children: [
          SizedBox(
            height: 190,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 38,
                sections: [
                  for (var i = 0; i < lines.length; i++)
                    PieChartSectionData(
                      value: lines[i].value,
                      color: MonthlyCashFlowPage._palette[
                      i % MonthlyCashFlowPage._palette.length],
                      radius: 50,
                      title: lines[i].value / total >= 0.08
                          ? '${(lines[i].value / total * 100).round()}%'
                          : '',
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (var i = 0; i < lines.length; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: MonthlyCashFlowPage._palette[
                        i % MonthlyCashFlowPage._palette.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${lines[i].key}  ${(lines[i].value / total * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarCard extends StatelessWidget {
  const _BarCard({required this.d, required this.selectedMonth});
  final YearData d;
  final int selectedMonth;

  static const _letters = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

  @override
  Widget build(BuildContext context) {
    var maxY = 0.0;
    for (final m in d.months) {
      maxY = max(maxY, max(m.income, m.expenses));
    }
    maxY = maxY <= 0 ? 100 : maxY * 1.2;

    return _Card(
      title: 'Monthly income vs expenses · ${d.year}',
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      interval: maxY / 4,
                      getTitlesWidget: (v, meta) => Text(
                        NumberFormat.compact().format(v),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (v, meta) {
                        final i = v.toInt();
                        if (i < 0 || i > 11) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _letters[i],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: i + 1 == selectedMonth
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: i + 1 == selectedMonth
                                  ? MonthlyCashFlowPage._indigo
                                  : MonthlyCashFlowPage._grey,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < 12; i++)
                    BarChartGroupData(
                      x: i,
                      barsSpace: 2,
                      barRods: [
                        BarChartRodData(
                          toY: d.months[i].income,
                          color: MonthlyCashFlowPage._green,
                          width: 6,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        BarChartRodData(
                          toY: d.months[i].expenses,
                          color: MonthlyCashFlowPage._red,
                          width: 6,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Dot(color: MonthlyCashFlowPage._green, label: 'Income'),
              SizedBox(width: 18),
              _Dot(color: MonthlyCashFlowPage._red, label: 'Expenses'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

class _AnnualCard extends StatelessWidget {
  const _AnnualCard({required this.d});
  final YearData d;

  Widget _row(String l, String v, {bool bold = false, Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            l,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          v,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    ),
  );

  String _monthLine(int? i) {
    if (i == null) return '-';
    return '${DateFormat('MMMM').format(DateTime(d.year, i + 1))}  '
        '(${MonthlyCashFlowPage.rm(d.months[i].net)})';
  }

  @override
  Widget build(BuildContext context) {
    final net = d.annualNet;
    final good = net >= 0;
    return _Card(
      title: 'Annual Summary · ${d.year}',
      child: Column(
        children: [
          _row('Annual income', MonthlyCashFlowPage.rm(d.annualIncome)),
          _row('Annual expenses', MonthlyCashFlowPage.rm(d.annualExpenses)),
          const Divider(height: 20),
          _row(
            good ? 'Annual net profit' : 'Annual net deficit',
            MonthlyCashFlowPage.rm(net),
            bold: true,
            color: good ? MonthlyCashFlowPage._green : MonthlyCashFlowPage._red,
          ),
          const Divider(height: 20),
          _row('Average monthly net', MonthlyCashFlowPage.rm(d.averageNet)),
          _row('Best month', _monthLine(d.bestMonth)),
          _row('Weakest month', _monthLine(d.worstMonth)),
          _row('Months with records', '${d.activeMonths.length} of 12'),
        ],
      ),
    );
  }
}

/// [Monthly | Annual] switch.
class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.annual, required this.onChanged});

  final bool annual;
  final ValueChanged<bool> onChanged;

  Widget _seg(String label, bool value) {
    final selected = annual == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? MonthlyCashFlowPage._indigo : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : MonthlyCashFlowPage._indigo,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFE8EAF6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [_seg('Monthly', false), _seg('Annual', true)]),
      ),
    );
  }
}

/// Annual view: Jan-Dec table with income, expenses and net per month.
class _MonthTableCard extends StatelessWidget {
  const _MonthTableCard({required this.d});

  final YearData d;

  static final _n = NumberFormat('#,##0');

  Widget _row(
      String a,
      String b,
      String c,
      String e, {
        bool bold = false,
        Color? netColor,
        Color? dim,
      }) {
    TextStyle st([Color? color]) => TextStyle(
      fontSize: 12,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: color ?? dim,
    );
    Widget cell(String t, int flex, TextAlign al, [Color? color]) => Expanded(
      flex: flex,
      child: Text(t, textAlign: al, style: st(color)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          cell(a, 2, TextAlign.left),
          cell(b, 3, TextAlign.right),
          cell(c, 3, TextAlign.right),
          cell(e, 3, TextAlign.right, netColor),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Month by month · ${d.year}',
      child: Column(
        children: [
          _row('Month', 'Income', 'Expenses', 'Net', bold: true),
          const Divider(height: 14),
          for (var i = 0; i < 12; i++)
            if (d.months[i].hasRecords)
              _row(
                DateFormat('MMM').format(DateTime(d.year, i + 1)),
                _n.format(d.months[i].income),
                _n.format(d.months[i].expenses),
                _n.format(d.months[i].net),
                netColor: d.months[i].net >= 0
                    ? MonthlyCashFlowPage._green
                    : MonthlyCashFlowPage._red,
              )
            else
              _row(
                DateFormat('MMM').format(DateTime(d.year, i + 1)),
                '-',
                '-',
                '-',
                dim: MonthlyCashFlowPage._grey,
              ),
          const Divider(height: 14),
          _row(
            'Total',
            _n.format(d.annualIncome),
            _n.format(d.annualExpenses),
            _n.format(d.annualNet),
            bold: true,
            netColor: d.annualNet >= 0
                ? MonthlyCashFlowPage._green
                : MonthlyCashFlowPage._red,
          ),
        ],
      ),
    );
  }
}
