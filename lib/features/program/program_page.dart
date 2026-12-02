import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/typography.dart';
import '../../core/widgets/text_scale.dart';
import '../../l10n/app_localizations.dart';
import 'program_provider.dart';
import 'widgets/event_sheet.dart';
import 'widgets/day_body.dart';
import 'widgets/ministry_filter.dart';
import 'widgets/month_body.dart';
import 'widgets/week_agenda.dart';
import 'widgets/week_strip.dart';
import 'widgets/year_body.dart';

class ProgramPage extends ConsumerWidget {
  const ProgramPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(programViewModelProvider);
    final vm = ref.read(programViewModelProvider.notifier);
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();

    final label = switch (s.view) {
      ProgramView.day => DateFormat.yMMMMEEEEd(locale).format(s.selected),
      ProgramView.week => _weekLabel(s.weekDays, locale),
      ProgramView.month => DateFormat.yMMMM(locale).format(s.focused),
      ProgramView.year => '${s.focused.year}',
    };

    Future<void> openFilter() async {
      final picked = await showMinistrySheet(
        context,
        ministries: s.ministries,
        selected: s.ministry,
      );
      if (picked != null) vm.setMinistry(picked == kAllMinistries ? null : picked);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: _ViewSwitch(
            view: s.view,
            showToday: !s.isCurrentPeriod,
            onView: vm.setView,
            onToday: vm.goToday,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              IconButton(
                iconSize: 32,
                tooltip: t.progPrevious,
                onPressed: vm.previous,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: heading(21, color: scheme.onSurface, height: 1.2),
                ),
              ),
              IconButton(
                iconSize: 32,
                tooltip: t.progNext,
                onPressed: vm.next,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        if (s.view == ProgramView.week)
          WeekStrip(
            days: s.weekDays,
            today: s.today,
            selected: s.selected,
            countOn: s.countOn,
            onTap: vm.selectDay,
          ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: KeyedSubtree(
              key: ValueKey(s.view),
              child: switch (s.view) {
                ProgramView.day => DayBody(
                  state: s,
                  onEventTap: (e) => showEventSheet(context, e),
                  onFilterTap: openFilter,
                ),
                ProgramView.week => WeekAgenda(
                  state: s,
                  onEventTap: (e) => showEventSheet(context, e),
                  onFilterTap: openFilter,
                ),
                ProgramView.month => MonthBody(
                  state: s,
                  onSelect: vm.selectDay,
                  onEventTap: (e) => showEventSheet(context, e),
                  onFilterTap: openFilter,
                ),
                ProgramView.year => YearBody(state: s, onMonthTap: vm.showMonth),
              },
            ),
          ),
        ),
      ],
    );
  }
}

String _weekLabel(List<DateTime> days, String locale) {
  final s = days.first;
  final e = days.last;
  if (s.month == e.month) {
    return '${s.day} – ${e.day} ${DateFormat.MMMM(locale).format(e)} ${e.year}';
  }
  final f = DateFormat('d MMM', locale);
  return '${f.format(s)} – ${f.format(e)} ${e.year}';
}

/// Day | Week | Month | Year switch with the Today button. With large text,
/// the Today button drops below the switch instead of squeezing it.
class _ViewSwitch extends StatelessWidget {
  const _ViewSwitch({
    required this.view,
    required this.showToday,
    required this.onView,
    required this.onToday,
  });

  final ProgramView view;
  final bool showToday;
  final ValueChanged<ProgramView> onView;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final segmented = SizedBox(
      width: double.infinity,
      child: CappedTextScale(
        max: 1.3,
        child: SegmentedButton<ProgramView>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
          segments: [
            ButtonSegment(value: ProgramView.day, label: Text(t.progDay)),
            ButtonSegment(value: ProgramView.week, label: Text(t.progWeek)),
            ButtonSegment(value: ProgramView.month, label: Text(t.progMonth)),
            ButtonSegment(value: ProgramView.year, label: Text(t.progYear)),
          ],
          selected: {view},
          onSelectionChanged: (v) => onView(v.first),
        ),
      ),
    );

    if (!showToday) return segmented;

    final today = FilledButton.tonal(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18),
      ),
      onPressed: onToday,
      child: Text(t.homeToday),
    );

    if (isLargeText(context)) {
      return Column(
        children: [
          segmented,
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: today),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: segmented),
        const SizedBox(width: 8),
        today,
      ],
    );
  }
}
