import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ncsda_app/core/app_state.dart';
import 'package:ncsda_app/core/theme/app_state.dart';

import '../../core/widgets/text_scale.dart';
import '../../l10n/app_localizations.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(t.navMore, style: tt.headlineMedium),
          const SizedBox(height: 24),
          Text(t.language, style: tt.titleMedium),
          const SizedBox(height: 8),
          CappedTextScale(
            max: 1.3,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'sw', label: Text('Kiswahili')),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (v) => ref.read(localeProvider.notifier).select(Locale(v.first)),
            ),
          ),
          const SizedBox(height: 24),
          Text('Theme', style: tt.titleMedium), // Or add a localized string like t.theme
          const SizedBox(height: 8),
          CappedTextScale(
            max: 1.3,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('Dark'),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (v) => ref.read(themeModeProvider.notifier).setThemeMode(v.first),
            ),
          ),
        ],
      ),
    );
  }
}
