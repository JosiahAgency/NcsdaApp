import 'package:material_ui/material_ui.dart';
import 'package:ncsda_app/core/theme/app_paper.dart';

import '../../../../core/widgets/raised_tap.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/give_models.dart';
import '../give_view_model.dart';
import 'brand_logo.dart';

/// Step 1: how would you like to give? Three big cards, each showing where
/// the money goes.
class MethodStep extends StatelessWidget {
  const MethodStep({super.key, required this.vm});

  final GiveViewModel vm;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Text(t.navGive, style: tt.headlineMedium),
        const SizedBox(height: 8),
        Text(t.giveHowIntro, style: tt.bodyLarge),
        const SizedBox(height: 20),
        for (final m in GiveMethod.values) ...[
          _MethodCard(method: m, vm: vm),
          const SizedBox(height: 14),
        ],
        const SizedBox(height: 4),
        const _ReceiptNote(),
      ],
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({required this.method, required this.vm});

  final GiveMethod method;
  final GiveViewModel vm;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tt = theme.textTheme;
    final scheme = theme.colorScheme;
    final paper = context.paper;
    final channel = kGivingChannels[method]!;

    final detail = method == GiveMethod.bank
        ? t.giveAccountValue(channel.number)
        : t.givePaybillValue(channel.number);
    final tag = method == GiveMethod.bank
        ? t.giveTagDetails
        : (vm.usesWebCheckout ? t.giveTagCheckout : t.giveTagInApp);

    return RaisedTap(
      onTap: () => vm.chooseMethod(method),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outline),
        boxShadow: paper.depth(1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            BrandLogo(method: method, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(channel.name, style: tt.titleLarge),
                  const SizedBox(height: 2),
                  Text(detail, style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 30, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}

/// Proposal 2.1: no accounts or giving history; the telco SMS is the receipt.
class _ReceiptNote extends StatelessWidget {
  const _ReceiptNote();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final paper = context.paper;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: paper.sheet,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: paper.edge),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              t.giveReceiptNote,
              style: theme.textTheme.bodyMedium?.copyWith(color: paper.ink),
            ),
          ),
        ],
      ),
    );
  }
}
