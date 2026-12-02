import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ncsda_app/features/about/about_sheet.dart';

import '../../core/app_state.dart';
import '../../core/theme/typography.dart';
import '../../l10n/app_localizations.dart';
import '../church/church_page.dart';
import '../program/widgets/event_sheet.dart';
import 'home_providers.dart';
import 'widgets/coming_up_card.dart';
import 'widgets/give_button.dart';
import 'widgets/sabbath_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(homeViewModelProvider);
    final tabs = ref.read(tabIndexProvider.notifier);
    final churchSection = ref.read(churchSectionProvider.notifier);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              // The logo is a button: a 48 x 48 tap area with a round ripple.
              Tooltip(
                message: t.homeLogoLabel,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => showAboutSheet(context),
                    child: Center(
                      child: Image.asset(
                        'assets/images/round/adventist-symbol-circle--black.png',
                        height: 40,
                        color: scheme.onSurface,
                        colorBlendMode: BlendMode.srcIn,
                        errorBuilder: (_, _, _) =>
                            Icon(Icons.church_outlined, size: 40, color: scheme.primary),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _greetingText(t, state.greeting),
                  style: heading(22, color: scheme.onSurface),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SabbathCard(
            state: state,
            onOrderOfService: () {
              churchSection.select(ChurchSection.service);
              tabs.select(1);
            },
            onBulletin: () {
              churchSection.select(ChurchSection.bulletin);
              tabs.select(1);
            },
          ),
          const SizedBox(height: 18),
          GiveButton(onTap: () => tabs.select(2), title: t.navGive, subtitle: t.homeGiveSubtitle),
          if (state.upcoming.isNotEmpty) ...[
            const SizedBox(height: 22),
            ComingUpCard(items: state.upcoming, onItemTap: (e) => showEventSheet(context, e)),
          ],
        ],
      ),
    );
  }
}

String _greetingText(AppLocalizations t, HomeGreeting g) => switch (g) {
  HomeGreeting.morning => t.homeGreetingMorning,
  HomeGreeting.afternoon => t.homeGreetingAfternoon,
  HomeGreeting.evening => t.homeGreetingEvening,
  HomeGreeting.sabbath => t.homeGreetingSabbath,
};
