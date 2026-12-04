import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/theme/typography.dart';
import '../program_provider.dart';

class YearBody extends StatelessWidget {
  const YearBody({super.key, required this.state, required this.onMonthTap});

  final ProgramState state;
  final ValueChanged<int> onMonthTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final months = [
      for (var month = 1; month <= 12; month++)
        DateTime(state.focused.year, month),
    ];

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.08,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: months.length,
      itemBuilder: (context, index) => _MiniMonth(
        month: months[index],
        locale: locale,
        state: state,
        onTap: () => onMonthTap(months[index].month),
      ),
    );
  }
}

class _MiniMonth extends StatelessWidget {
  const _MiniMonth({
    required this.month,
    required this.locale,
    required this.state,
    required this.onTap,
  });

  final DateTime month;
  final String locale;
  final ProgramState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weeks = monthGrid(month);
    final weekdays = weekDaysOf(month);
    final weekdayFormat = DateFormat.E(locale);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Column(
            children: [
              Text(
                DateFormat.MMMM(locale).format(month),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  for (final day in weekdays)
                    Expanded(
                      child: Center(
                        child: Text(
                          weekdayFormat.format(day).substring(0, 1),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              for (final week in weeks)
                Expanded(
                  child: Row(
                    children: [
                      for (final day in week)
                        Expanded(
                          child: day == null
                              ? const SizedBox.shrink()
                              : _MiniDay(day: day, count: state.countOn(day)),
                        ),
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

class _MiniDay extends StatelessWidget {
  const _MiniDay({required this.day, required this.count});

  final DateTime day;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSabbath = day.weekday == DateTime.saturday;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isSabbath)
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          Text(
            '${day.day}',
            style: heading(
              11,
              weight: isSabbath ? FontWeight.w800 : FontWeight.w500,
              color: scheme.onSurface,
            ),
          ),
          if (count > 0)
            Positioned(
              bottom: 0,
              child: Container(
                width: 3,
                height: 3,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
