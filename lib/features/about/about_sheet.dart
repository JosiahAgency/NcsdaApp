import 'package:material_ui/material_ui.dart';

import '../../../core/theme/typography.dart';
import '../../../l10n/app_localizations.dart';

/// Opens when the logo on Home is tapped.
Future<void> showAboutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _AboutSheet(),
  );
}

class _AboutSheet extends StatelessWidget {
  const _AboutSheet();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    // Scrolls, so it never overflows with a large phone font size.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: scheme.outlineVariant,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 24),
          Image.asset(
            'assets/images/round/adventist-symbol-circle--black.png',
            height: 88,
            color: scheme.onSurface,
            colorBlendMode: BlendMode.srcIn,
            errorBuilder: (_, __, ___) =>
                Icon(Icons.church_outlined, size: 88, color: scheme.primary),
          ),
          const SizedBox(height: 16),
          Text(
            t.aboutChurchName,
            textAlign: TextAlign.center,
            style: heading(24, color: scheme.onSurface, height: 1.2),
          ),
          const SizedBox(height: 6),
          Text(
            'NCSDA',
            style: tt.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: scheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 14),
          Text(t.aboutBlurb, textAlign: TextAlign.center, style: tt.bodyLarge),
          const SizedBox(height: 24),
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.done)),
        ],
      ),
    );
  }
}
