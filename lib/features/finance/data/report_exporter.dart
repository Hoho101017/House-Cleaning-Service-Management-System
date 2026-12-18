import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../domain/cash_flow.dart';

/// Builds the monthly statement (PDF, FR-14) and the Excel export (FR-15),
/// then opens the phone's share sheet (save to Files / Drive / WhatsApp / email).
class ReportExporter {
  static final _money = NumberFormat('#,##0.00');
  static String rm(double v) => 'RM ${_money.format(v)}';

  static String _monthName(int year, int month) =>
      DateFormat('MMMM yyyy').format(DateTime(year, month));

  // Expense lines for one month: business categories + salaries.
  static List<MapEntry<String, double>> expenseLines(MonthTotals m) {
    final cats = m.byType.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [
      for (final e in cats) MapEntry(e.key.label, e.value),
      if (m.salary > 0) MapEntry('Staff Salaries', m.salary),
    ];
  }

  // ------------------------------------------------------------ PDF
  static Future<Uint8List> buildStatementPdf(
      YearData d,
      int month, {
        bool annual = false,
      }) async {
    final m = annual ? d.yearTotals : d.months[month - 1];
    final isProfit = m.net >= 0;
    final doc = pw.Document();

    pw.Widget line(String label, String value, {bool bold = false}) =>
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                label,
                style: pw.TextStyle(
                  fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                ),
              ),
              pw.Text(
                value,
                style: pw.TextStyle(
                  fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                ),
              ),
            ],
          ),
        );

    pw.Widget heading(String t) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 14, bottom: 4),
      child: pw.Text(
        t,
        style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
      ),
    );

    pw.Widget row4(String a, String b, String c, String e, {bool bold = false}) {
      final st = pw.TextStyle(
        fontSize: 10,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      );
      pw.Widget cell(String x, int flex, pw.TextAlign al) => pw.Expanded(
        flex: flex,
        child: pw.Text(x, style: st, textAlign: al),
      );
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          children: [
            cell(a, 3, pw.TextAlign.left),
            cell(b, 3, pw.TextAlign.right),
            cell(c, 3, pw.TextAlign.right),
            cell(e, 3, pw.TextAlign.right),
          ],
        ),
      );
    }

    doc.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          pw.Text(
            annual ? 'Annual Cash Flow Statement' : 'Monthly Cash Flow Statement',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(annual ? '${d.year}' : _monthName(d.year, month)),
          pw.Divider(),

          heading('Income'),
          line('Service income (paid bookings)', rm(m.income)),
          line('Total Income', rm(m.income), bold: true),

          heading('Expenses'),
          if (expenseLines(m).isEmpty) line('No expenses recorded', rm(0)),
          for (final e in expenseLines(m)) line(e.key, rm(e.value)),
          pw.Divider(),
          line('Total Expenses', rm(m.expenses), bold: true),

          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: isProfit ? pdf.PdfColors.green100 : pdf.PdfColors.red100,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: line(
              'Net Cash Flow (${isProfit ? 'Profit' : 'Deficit'})',
              rm(m.net),
              bold: true,
            ),
          ),

          if (annual) ...[
            heading('Month by Month'),
            row4('Month', 'Income', 'Expenses', 'Net', bold: true),
            pw.Divider(),
            for (var i = 0; i < 12; i++)
              if (d.months[i].hasRecords)
                row4(
                  DateFormat('MMMM').format(DateTime(d.year, i + 1)),
                  rm(d.months[i].income),
                  rm(d.months[i].expenses),
                  rm(d.months[i].net),
                ),
          ] else ...[
            heading('Annual Summary ${d.year}'),
            line('Annual income', rm(d.annualIncome)),
            line('Annual expenses', rm(d.annualExpenses)),
            line(
              d.annualNet >= 0 ? 'Annual net profit' : 'Annual net deficit',
              rm(d.annualNet),
              bold: true,
            ),
          ],
          pw.SizedBox(height: 16),
          pw.Text(
            'Generated on ${DateFormat('d MMM yyyy').format(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 9, color: pdf.PdfColors.grey700),
          ),
        ],
      ),
    );
    return doc.save();
  }

  // ---------------------------------------------------------- Excel
  static List<int> buildExcel(YearData d, int month, {bool annual = false}) {
    final m = annual ? d.yearTotals : d.months[month - 1];
    final day = DateFormat('yyyy-MM-dd');
    final ex = Excel.createExcel();

    TextCellValue t(String s) => TextCellValue(s);
    DoubleCellValue n(double v) => DoubleCellValue(double.parse(v.toStringAsFixed(2)));

    // Summary
    final s = ex['Summary'];
    s.appendRow([
      t(annual ? 'Annual Cash Flow Statement' : 'Monthly Cash Flow Statement'),
      t(annual ? '${d.year}' : _monthName(d.year, month)),
    ]);
    s.appendRow([t('')]);
    s.appendRow([t('Total Income'), n(m.income)]);
    for (final e in expenseLines(m)) {
      s.appendRow([t('  ${e.key}'), n(e.value)]);
    }
    s.appendRow([t('Total Expenses'), n(m.expenses)]);
    s.appendRow([t(m.net >= 0 ? 'Net Profit' : 'Net Deficit'), n(m.net)]);

    // Income
    final inc = ex['Income'];
    inc.appendRow([t('Payment ID'), t('Payment Date'), t('Amount (RM)')]);
    for (final r in d.income.where((r) => annual || r.date.month == month)) {
      inc.appendRow([IntCellValue(r.paymentId), t(day.format(r.date)), n(r.amount)]);
    }

    // Business expenses
    final exp = ex['Business Expenses'];
    exp.appendRow([t('Date'), t('Type'), t('Receipt No.'), t('Amount (RM)')]);
    for (final r in d.expenses.where((r) => annual || r.date.month == month)) {
      exp.appendRow([
        t(day.format(r.date)),
        t(r.typeLabel),
        t(r.receiptNumber ?? ''),
        n(r.amount),
      ]);
    }

    // Salaries
    final sal = ex['Salaries'];
    sal.appendRow([t('Worker ID'), t('Total Jobs'), t('Total Salary (RM)')]);
    for (final r in d.salaries.where((r) => annual || r.month == month)) {
      sal.appendRow([IntCellValue(r.workerId), IntCellValue(r.jobs), n(r.total)]);
    }

    if (annual) {
      final mo = ex['Monthly'];
      mo.appendRow([
        t('Month'), t('Income (RM)'), t('Business Expenses (RM)'),
        t('Salaries (RM)'), t('Net (RM)'),
      ]);
      for (var i = 0; i < 12; i++) {
        final x = d.months[i];
        mo.appendRow([
          t(DateFormat('MMMM').format(DateTime(d.year, i + 1))),
          n(x.income), n(x.businessExpenses), n(x.salary), n(x.net),
        ]);
      }
    }

    ex.delete('Sheet1');
    return ex.save() ?? <int>[];
  }

  // ---------------------------------------------------------- share
  static Future<void> shareBytes({
    required String fileName,
    required List<int> bytes,
    required String mimeType,
  }) async {
    final file = File('${Directory.systemTemp.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: fileName,
      ),
    );
  }
}
