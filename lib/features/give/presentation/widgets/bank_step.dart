import 'package:material_ui/material_ui.dart';
import 'package:ncsda_app/core/theme/app_paper.dart';

import '../../../../core/widgets/raised_tap.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/give_models.dart';
import '../give_view_model.dart';
import 'brand_logo.dart';
import 'give_common.dart';

/// Bank giving: account details only, nothing is paid inside the app.
/// The chosen reason becomes the payment reference, always visible at the
/// foot of the screen with a Copy button.
class BankStep extends StatelessWidget {
  const BankStep({super.key, required this.state, required this.vm});

  final GiveState state;
  final GiveViewModel vm;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tt = theme.textTheme;
    final scheme = theme.colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final channel = kGivingChannels[GiveMethod.bank]!;
    final reason = state.bankReason;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              GiveHeader(title: t.giveBankTitle, onBack: vm.backToMethods),
              const SizedBox(height: 14),
              SoftCard(
                padding: const EdgeInsets.fromLTRB(18, 8, 10, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const BrandLogo(method: GiveMethod.bank, size: 48),
                        const SizedBox(width: 14),
                        Expanded(
                          child: DetailRow(
                            label: t.giveBankName,
                            value: channel.bankName ?? channel.name,
                          ),
                        ),
                      ],
                    ),
                    Divider(height: 1, color: scheme.outline),
                    DetailRow(
                      label: t.giveBankAccount,
                      value: channel.number,
                      copyValue: channel.number,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(t.giveBankReasonTitle, style: tt.titleLarge),
              const SizedBox(height: 4),
              Text(t.giveBankReasonHelp, style: tt.bodyLarge),
              const SizedBox(height: 12),
              for (final c in state.categories) ...[
                _ReasonTile(
                  name: c.name(lang),
                  selected: c.id == reason?.id,
                  onTap: () => vm.selectBankReason(c.id),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
              Text(t.giveBankNote, style: tt.bodyMedium),
            ],
          ),
        ),
        if (reason != null)
          GiveBottomBar(
            child: DetailRow(
              label: t.giveBankReference,
              value: reason.accountRef,
              copyValue: reason.accountRef,
            ),
          ),
      ],
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({required this.name, required this.selected, required this.onTap});

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final paper = context.paper;

    final tileFill = selected ? scheme.secondaryContainer.withValues(alpha: 0.7) : scheme.surface;
    final borderColor = selected ? scheme.primary : scheme.outline;
    final iconColor = selected ? scheme.primary : scheme.onSurface.withValues(alpha: 0.65);
    final textColor = selected ? scheme.onSecondaryContainer : scheme.onSurface;

    return RaisedTap(
      onTap: onTap,
      decoration: BoxDecoration(
        color: tileFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: selected ? 2 : 1),
        boxShadow: paper.depth(1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: textColor,
                  fontWeight: selected ? FontWeight.w700 : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
