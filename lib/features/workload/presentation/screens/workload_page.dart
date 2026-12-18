import 'package:housekeeping_management_system/features/workload/providers/workload_provider.dart';
import 'package:housekeeping_management_system/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:housekeeping_management_system/features/worker/data/worker.dart';
import 'package:housekeeping_management_system/features/worker/presentation/screens/worker_detail.dart';

import '../../data/workload.dart';

// Theme colour used
const Color _primaryIndigo = AppColors.primaryIndigo;
const Color _darkIndigo = AppColors.darkIndigo;
const Color _lightIndigo = Color(0xFFE8EAF6);
const Color _lightYellow = Color(0xFFFFF8E1);
const Color _background = Color(0xFFF5F6FC);
const Color _darkText = Color(0xFF263238);
const Color _greyText = Color(0xFF757B91);

/* Worker Workload: how many hours each worker has completed and has 
   scheduled in the chosen day, week or month*/
class WorkerWorkloadPage extends ConsumerWidget {
  const WorkerWorkloadPage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(workloadRowsProvider);
    try {
      await ref.read(workloadRowsProvider.future);
    } catch (_) {
      // The error state is shown by the list itself.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(visibleWorkloadProvider);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Worker Workload',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: _primaryIndigo,
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              const _PeriodCard(),
              const SizedBox(height: 12),
              const _SortFilterCard(),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Completed: services that have ended. '
                  'Scheduled: services not ended yet.',
                  style: TextStyle(fontSize: 12, color: _greyText),
                ),
              ),
              const SizedBox(height: 12),
              rows.when(
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: CircularProgressIndicator(color: _primaryIndigo),
                  ),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: WorkerLoadErrorView(
                    message: 'Could not load the workload.\n\n$e',
                    onRetry: () => _refresh(ref),
                  ),
                ),
                data: (items) => items.isEmpty
                    ? const _EmptyState()
                    : Column(
                        children: [
                          for (final row in items) ...[
                            _WorkloadCard(row),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Period card
/// Day / Week / Month buttons, previous / next, calendar and Today
class _PeriodCard extends ConsumerWidget {
  const _PeriodCard();

  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref,
    DateTime current,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme
              .copyWith(primary: _primaryIndigo),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      ref.read(workloadControlsProvider.notifier).setDate(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controls = ref.watch(workloadControlsProvider);
    final notifier = ref.read(workloadControlsProvider.notifier);
    final range = ref.watch(workloadRangeProvider);
    final showingToday = rangeFor(controls.period, DateTime.now()) == range;

    return _WhiteCard(
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<WorkloadPeriod>(
              style: SegmentedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _primaryIndigo,
                selectedBackgroundColor: _primaryIndigo,
                selectedForegroundColor: Colors.white,
              ),
              showSelectedIcon: false,
              segments: [
                for (final p in WorkloadPeriod.values)
                  ButtonSegment(value: p, label: Text(p.label)),
              ],
              selected: {controls.period},
              onSelectionChanged: (s) => notifier.setPeriod(s.first),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous ${controls.period.label.toLowerCase()}',
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: _primaryIndigo,
                ),
                onPressed: () => notifier.shift(-1),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _pickDate(context, ref, controls.date),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          size: 18,
                          color: _primaryIndigo,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            formatRange(controls.period, range),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: _darkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next ${controls.period.label.toLowerCase()}',
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: _primaryIndigo,
                ),
                onPressed: () => notifier.shift(1),
              ),
            ],
          ),
          if (!showingToday)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: _primaryIndigo),
                onPressed: notifier.today,
                icon: const Icon(Icons.today_rounded, size: 18),
                label: const Text('Today'),
              ),
            ),
        ],
      ),
    );
  }
}

// sort and filter card

class _SortFilterCard extends ConsumerWidget {
  const _SortFilterCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controls = ref.watch(workloadControlsProvider);
    final notifier = ref.read(workloadControlsProvider.notifier);

    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Label('Sort by'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final key in WorkloadSortKey.values)
                _OptionChip(
                  label: key.label,
                  selected: controls.sortKey == key,
                  onTap: () => notifier.setSortKey(key),
                ),
              ActionChip(
                avatar: Icon(
                  controls.ascending
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 18,
                  color: Colors.white,
                ),
                label: Text(
                  controls.ascending ? 'Least first' : 'Most first',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: _primaryIndigo,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                onPressed: notifier.toggleDirection,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _Label('Worker type'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _OptionChip(
                label: 'All',
                selected: controls.typeFilter == null,
                onTap: () => notifier.setTypeFilter(null),
              ),
              for (final type in WorkerType.values)
                _OptionChip(
                  label: type.label,
                  icon: workerTypeIcon(type),
                  selected: controls.typeFilter == type,
                  onTap: () => notifier.setTypeFilter(type),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : _primaryIndigo;
    return ChoiceChip(
      avatar: icon == null ? null : Icon(icon, size: 18, color: foreground),
      label: Text(label),
      labelStyle: TextStyle(color: foreground, fontWeight: FontWeight.w600),
      selected: selected,
      showCheckmark: false,
      selectedColor: _primaryIndigo,
      backgroundColor: _background,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) => onTap(),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.bold,
      color: _greyText,
    ),
  );
}

// worker card
// display worker name type and hours figure
class _WorkloadCard extends StatelessWidget {
  const _WorkloadCard(this.row);

  final WorkerWorkload row;

  String get _initial {
    final name = row.name.trim();
    if (name.isEmpty) return '?';
    return String.fromCharCode(name.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: _lightIndigo,
            child: Text(
              _initial,
              style: const TextStyle(
                color: _primaryIndigo,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(workerTypeIcon(row.type), size: 14, color: _greyText),
                    const SizedBox(width: 4),
                    Text(
                      row.type.label,
                      style: const TextStyle(fontSize: 12, color: _greyText),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _HoursPill(
                label: 'Completed',
                hours: row.completedHours,
                background: _lightIndigo,
                foreground: _primaryIndigo,
              ),
              const SizedBox(height: 6),
              _HoursPill(
                label: 'Scheduled',
                hours: row.scheduledHours,
                background: _lightYellow,
                foreground: _darkIndigo,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HoursPill extends StatelessWidget {
  const _HoursPill({
    required this.label,
    required this.hours,
    required this.background,
    required this.foreground,
  });

  final String label;
  final double hours;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label ${formatHours(hours)}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Icon(Icons.work_history_rounded, size: 56, color: _lightIndigo),
          SizedBox(height: 12),
          Text(
            'No workers to show.',
            style: TextStyle(fontSize: 15, color: _greyText),
          ),
        ],
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shadowColor: _primaryIndigo.withValues(alpha: 0.08),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }
}
