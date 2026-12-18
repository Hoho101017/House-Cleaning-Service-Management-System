import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/cash_flow_repository.dart';
import '../../domain/cash_flow.dart';

final cashFlowRepositoryProvider = Provider<CashFlowRepository>(
      (ref) => CashFlowRepository(Supabase.instance.client),
);

/// The month shown on the Monthly Cash Flow page (first day of the month).
class CashFlowMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void set(DateTime d) => state = DateTime(d.year, d.month);
}

final cashFlowMonthProvider =
NotifierProvider<CashFlowMonthNotifier, DateTime>(CashFlowMonthNotifier.new);

/// Data for the whole selected YEAR. Switching months inside the same year
/// does not reload; crossing into another year does. autoDispose = it is
/// re-read every time the page is opened, so new expenses always show up.
final cashFlowYearDataProvider = FutureProvider.autoDispose<YearData>((ref) {
  final year = ref.watch(cashFlowMonthProvider.select((d) => d.year));
  return ref.watch(cashFlowRepositoryProvider).fetchYear(year);
});

enum CashFlowMode { daily, monthly, annual }

/// Monthly, Daily or Annual view (the admin chooses on the page).
class CashFlowModeNotifier extends Notifier<CashFlowMode> {
  @override
  CashFlowMode build() => CashFlowMode.monthly;

  void set(CashFlowMode m) => state = m;
}

final cashFlowModeProvider =
NotifierProvider<CashFlowModeNotifier, CashFlowMode>(CashFlowModeNotifier.new);

/// THIS calendar month's net profit (income - expenses), for the Home banner.
/// Independent of the month selected on the Cash Flow page.
final currentMonthNetProvider = FutureProvider.autoDispose<double>((ref) async {
  final now = DateTime.now();
  final data = await ref.watch(cashFlowRepositoryProvider).fetchYear(now.year);
  return data.months[now.month - 1].net;
});

/// The day shown in the Daily view (default = today, never in the future).
/// Choosing a day also moves the month, so the right year is loaded.
class CashFlowDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  void set(DateTime d) {
    state = DateTime(d.year, d.month, d.day);
    ref.read(cashFlowMonthProvider.notifier).set(d);
  }
}

final cashFlowDayProvider =
NotifierProvider<CashFlowDayNotifier, DateTime>(CashFlowDayNotifier.new);
