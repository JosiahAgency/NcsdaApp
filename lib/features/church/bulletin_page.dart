import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'church_data.dart';

class BulletinPage extends StatelessWidget {
  const BulletinPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.churchBulletinIssue, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                Text(
                  DateFormat.yMMMMd(locale).format(decemberBulletin.date),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  decemberBulletin.theme,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text('${t.churchKeyText}: ${decemberBulletin.scripture}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final section in decemberBulletin.sections)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(section.body),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
