import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ncsda_app/core/theme/app_theme.dart';
import 'package:ncsda_app/features/church/church_data.dart';
import 'package:ncsda_app/features/church/church_page.dart';
import 'package:ncsda_app/features/home/home_providers.dart';
import 'package:ncsda_app/features/program/program_provider.dart';
import 'package:ncsda_app/l10n/app_localizations.dart';

void main() {
  const sabbathDays = [5, 12, 19, 26];

  test('home message uses the bulletin data for each December Sabbath', () {
    for (final day in sabbathDays) {
      final state = composeHome(DateTime(2026, 12, day, 12), const []);

      expect(state.messageDate, DateTime(2026, 12, day));
      expect(state.message.theme, 'Love Beyond Measure');
      expect(state.message.scripture, 'Psalm 63:3');
      expect(state.message.speaker, 'Pr. Melak A. Tsegaw');
    }
  });

  test(
    'programme contains the printed Sabbath School and Divine Service order',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final events = container.read(programViewModelProvider).events;

      for (final day in sabbathDays) {
        final sabbathEvents = events
            .where(
              (event) =>
                  event.start.year == 2026 &&
                  event.start.month == 12 &&
                  event.start.day == day,
            )
            .toList();

        expect(sabbathEvents.map((event) => event.title), [
          'Sabbath School',
          'Divine Service',
        ]);
        expect(sabbathEvents.first.start.hour, 7);
        expect(sabbathEvents.first.start.minute, 45);
        expect(sabbathEvents.last.start.hour, 9);
        expect(
          sabbathEvents.every((event) => event.description == null),
          isTrue,
        );
      }
    },
  );

  test(
    'Sabbath order is independently available for each December Sabbath',
    () {
      for (final day in sabbathDays) {
        final service = sabbathProgramFor(DateTime(2026, 12, day));

        expect(service, isNotNull);
        expect(service!.theme, 'Love Beyond Measure');
        expect(service.blocks.map((block) => block.title), [
          'Sabbath School',
          'Divine Service',
        ]);
        expect(
          service.blocks.last.items.any(
            (item) => item.facilitator == 'Pr. Melak A. Tsegaw',
          ),
          isTrue,
        );
      }

      expect(sabbathProgramFor(DateTime(2026, 12, 6)), isNull);
    },
  );

  test('programme calendar supports day and year navigation', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(programViewModelProvider.notifier);

    controller.setView(ProgramView.day);
    final selectedDay = container.read(programViewModelProvider).selected;
    controller.next();
    expect(
      container.read(programViewModelProvider).selected,
      DateTime(selectedDay.year, selectedDay.month, selectedDay.day + 1),
    );

    controller.setView(ProgramView.year);
    final displayedYear = container.read(programViewModelProvider).focused.year;
    controller.previous();
    expect(
      container.read(programViewModelProvider).focused.year,
      displayedYear - 1,
    );
    controller.showMonth(12);
    expect(container.read(programViewModelProvider).view, ProgramView.month);
    expect(container.read(programViewModelProvider).focused.month, 12);
  });

  testWidgets('Church tab keeps calendar, service, and bulletin separate', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildLightTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ChurchPage()),
        ),
      ),
    );

    expect(find.text('Programme'), findsOneWidget);
    expect(find.text('Day'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Year'), findsOneWidget);

    await tester.tap(find.text('Sabbath').first);
    await tester.pumpAndSettle();
    expect(find.text('Order of service'), findsOneWidget);

    await tester.tap(find.text('Bulletin').first);
    await tester.pumpAndSettle();
    expect(find.text('Bulletin issue'), findsOneWidget);
  });
}
