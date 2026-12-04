import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../program_provider.dart';
import 'day_group_card.dart';
import 'ministry_filter.dart';

class DayBody extends StatelessWidget {
  const DayBody({
    super.key,
    required this.state,
    required this.onEventTap,
    required this.onFilterTap,
  });

  final ProgramState state;
  final ValueChanged<ProgramEvent> onEventTap;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MinistryPill(
            label: state.ministry ?? t.progAllMinistries,
            active: state.ministry != null,
            onTap: onFilterTap,
          ),
          const SizedBox(height: 16),
          DayGroupCard(
            day: state.selected,
            events: state.eventsOn(state.selected),
            today: state.today,
            now: state.now,
            onEventTap: onEventTap,
          ),
        ],
      ),
    );
  }
}
