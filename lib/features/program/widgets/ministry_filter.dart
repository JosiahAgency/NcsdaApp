import 'package:material_ui/material_ui.dart';
import 'package:ncsda_app/core/theme/app_paper.dart';

import '../../../core/theme/typography.dart';
import '../../../core/widgets/raised_tap.dart';
import '../../../l10n/app_localizations.dart';

/// Returned by [showMinistrySheet] when "All ministries" is picked
/// (null means the sheet was dismissed).
const kAllMinistries = '';

class MinistryPill extends StatelessWidget {
  const MinistryPill({super.key, required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final paper = context.paper;

    final fg = active ? scheme.onSecondaryContainer : scheme.onSurface;
    final iconColor = active ? scheme.onSecondaryContainer : scheme.primary;

    return RaisedTap(
      onTap: onTap,
      radius: 24,
      decoration: BoxDecoration(
        color: active ? scheme.secondaryContainer : scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: active ? scheme.primary.withValues(alpha: 0.35) : scheme.outline),
        boxShadow: paper.depth(1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune_rounded, size: 20, color: iconColor),
            const SizedBox(width: 8),
            Flexible(
              child: Text(label, style: theme.textTheme.titleMedium?.copyWith(color: fg)),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded, color: iconColor),
          ],
        ),
      ),
    );
  }
}

Future<String?> showMinistrySheet(
  BuildContext context, {
  required List<String> ministries,
  required String? selected,
}) {
  final paper = context.paper;

  return showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: paper.sheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      final t = AppLocalizations.of(ctx)!;
      final theme = Theme.of(ctx);
      final tt = theme.textTheme;
      final scheme = theme.colorScheme;
      final sheetPaper = ctx.paper;

      Widget option(String label, String value, bool isSelected) => ListTile(
        minTileHeight: 56,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        title: Text(
          label,
          style: tt.titleMedium?.copyWith(
            color: sheetPaper.ink,
            fontWeight: isSelected ? FontWeight.w800 : null,
          ),
        ),
        trailing: isSelected ? Icon(Icons.check_circle, color: scheme.primary) : null,
        onTap: () => Navigator.pop(ctx, value),
      );

      return ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(top: 20, bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(t.progChooseMinistry, style: heading(22, color: sheetPaper.ink)),
          ),
          option(t.progAllMinistries, kAllMinistries, selected == null),
          for (final m in ministries) option(m, m, selected == m),
        ],
      );
    },
  );
}
