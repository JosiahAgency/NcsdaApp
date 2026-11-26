import 'package:material_ui/material_ui.dart';
import 'package:ncsda_app/core/theme/app_paper.dart';

import '../../domain/give_models.dart';

/// Where each official logo file goes. Drop the files into assets/images/brands/
/// with exactly these names (see the README in that folder).
const kBrandLogoAssets = <GiveMethod, String>{
  GiveMethod.mpesa: 'assets/images/brands/mpesa.png',
  GiveMethod.airtel: 'assets/images/brands/airtel.png',
  GiveMethod.bank: 'assets/images/brands/stanbic.png',
};

/// The official logo on a white tile, so each brand's own colours always read
/// correctly. Until a file is added, a neutral icon is shown in its place, so
/// the screen never breaks.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.method, this.size = 64});

  final GiveMethod method;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final paper = context.paper;

    final fallback = switch (method) {
      GiveMethod.mpesa => Icons.smartphone,
      GiveMethod.airtel => Icons.sim_card,
      GiveMethod.bank => Icons.account_balance,
    };

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.25),
        border: Border.all(color: scheme.outline),
        boxShadow: paper.depth(1),
      ),
      child: Image.asset(
        kBrandLogoAssets[method]!,
        fit: BoxFit.contain,
        excludeFromSemantics: true, // the name is already written next to it
        errorBuilder: (_, __, ___) => Icon(fallback, size: size * 0.5, color: scheme.primary),
      ),
    );
  }
}
