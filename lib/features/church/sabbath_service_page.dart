import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../l10n/app_localizations.dart';
import 'church_data.dart';

class SabbathServiceDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = appNow();
    final today = DateTime(now.year, now.month, now.day);
    final daysUntilSabbath = (DateTime.saturday - today.weekday) % 7;
    return DateTime(today.year, today.month, today.day + daysUntilSabbath);
  }

  void previous() => state = DateTime(state.year, state.month, state.day - 7);

  void next() => state = DateTime(state.year, state.month, state.day + 7);
}

final sabbathServiceDateProvider =
    NotifierProvider<SabbathServiceDateNotifier, DateTime>(
      SabbathServiceDateNotifier.new,
    );

class SabbathServicePage extends ConsumerWidget {
  const SabbathServicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final date = ref.watch(sabbathServiceDateProvider);
    final controller = ref.read(sabbathServiceDateProvider.notifier);
    final program = sabbathProgramFor(date);
    final locale = Localizations.localeOf(context).toString();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          t.orderOfService,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              tooltip: t.progPrevious,
              onPressed: controller.previous,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMMEEEEd(locale).format(date),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: t.progNext,
              onPressed: controller.next,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (program == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(t.churchNoOrder),
            ),
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.theme,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text('${program.scripture} · ${program.speaker}'),
                  const SizedBox(height: 10),
                  Text(program.venue),
                  if (program.occasion != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      program.occasion!,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          for (final block in program.blocks) ...[
            const SizedBox(height: 14),
            _ServiceBlockCard(block: block),
          ],
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.churchServiceTeams,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  for (final detail in program.additionalDetails) ...[
                    Text(detail),
                    if (detail != program.additionalDetails.last)
                      const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ServiceBlockCard extends StatelessWidget {
  const _ServiceBlockCard({required this.block});

  final ServiceBlock block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(block.title, style: theme.textTheme.titleLarge),
                ),
                Text(block.time, style: theme.textTheme.labelLarge),
              ],
            ),
            const Divider(height: 24),
            for (final item in block.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.activity, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(item.facilitator, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
