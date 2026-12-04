import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/text_scale.dart';
import '../../l10n/app_localizations.dart';
import '../program/program_page.dart';
import 'bulletin_page.dart';
import 'sabbath_service_page.dart';

enum ChurchSection { calendar, service, bulletin }

class ChurchSectionNotifier extends Notifier<ChurchSection> {
  @override
  ChurchSection build() => ChurchSection.calendar;

  void select(ChurchSection section) => state = section;
}

final churchSectionProvider =
    NotifierProvider<ChurchSectionNotifier, ChurchSection>(
      ChurchSectionNotifier.new,
    );

class ChurchPage extends ConsumerWidget {
  const ChurchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final selected = ref.watch(churchSectionProvider);
    final controller = ref.read(churchSectionProvider.notifier);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: SizedBox(
              width: double.infinity,
              child: CappedTextScale(
                max: 1.2,
                child: SegmentedButton<ChurchSection>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  segments: [
                    ButtonSegment(
                      value: ChurchSection.calendar,
                      label: Text(t.churchCalendar),
                    ),
                    ButtonSegment(
                      value: ChurchSection.service,
                      label: Text(t.churchService),
                    ),
                    ButtonSegment(
                      value: ChurchSection.bulletin,
                      label: Text(t.churchBulletin),
                    ),
                  ],
                  selected: {selected},
                  onSelectionChanged: (sections) =>
                      controller.select(sections.first),
                ),
              ),
            ),
          ),
          Expanded(
            child: switch (selected) {
              ChurchSection.calendar => const ProgramPage(),
              ChurchSection.service => const SabbathServicePage(),
              ChurchSection.bulletin => const BulletinPage(),
            },
          ),
        ],
      ),
    );
  }
}
