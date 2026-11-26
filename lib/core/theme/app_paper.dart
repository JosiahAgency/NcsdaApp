import 'package:material_ui/material_ui.dart';

@immutable
class AppPaperTheme extends ThemeExtension<AppPaperTheme> {
  const AppPaperTheme({
    required this.sheet,
    required this.sheetShade,
    required this.edge,
    required this.ink,
    required this.shadowTint,
  });

  final Color sheet;
  final Color sheetShade;
  final Color edge;
  final Color ink;
  final Color shadowTint;

  // Light: Warm printed paper
  static const light = AppPaperTheme(
    sheet: Color(0xFFFBF6EA),
    sheetShade: Color(0xFFF1E9D3),
    edge: Color(0xFFE2D7BC),
    ink: Color(0xFF2A2418),
    shadowTint: Color(0xFF0E2A57),
  );

  // Dark: Deep warm charcoal/espresso paper
  static const dark = AppPaperTheme(
    sheet: Color(0xFF1E2226),
    sheetShade: Color(0xFF16191C),
    edge: Color(0xFF32383E),
    ink: Color(0xFFEDE8DC),
    shadowTint: Color(0xFF000000),
  );

  List<BoxShadow> depth(int level) {
    const contact = [2.0, 4.0, 6.0];
    const ambient = [10.0, 22.0, 36.0];
    const lift = [4.0, 10.0, 18.0];
    final i = (level - 1).clamp(0, 2);

    // Stronger opacity in dark mode so shadows remain visible against dark backgrounds
    final isDark = shadowTint == const Color(0xFF000000);
    final contactAlpha = isDark ? 0.35 : 0.14;
    final ambientAlpha = isDark ? 0.45 : 0.16;

    return [
      BoxShadow(
        color: shadowTint.withValues(alpha: contactAlpha),
        blurRadius: contact[i],
        offset: Offset(0, contact[i] / 2),
      ),
      BoxShadow(
        color: shadowTint.withValues(alpha: ambientAlpha),
        blurRadius: ambient[i],
        offset: Offset(0, lift[i]),
      ),
    ];
  }

  @override
  AppPaperTheme copyWith({
    Color? sheet,
    Color? sheetShade,
    Color? edge,
    Color? ink,
    Color? shadowTint,
  }) {
    return AppPaperTheme(
      sheet: sheet ?? this.sheet,
      sheetShade: sheetShade ?? this.sheetShade,
      edge: edge ?? this.edge,
      ink: ink ?? this.ink,
      shadowTint: shadowTint ?? this.shadowTint,
    );
  }

  @override
  AppPaperTheme lerp(ThemeExtension<AppPaperTheme>? other, double t) {
    if (other is! AppPaperTheme) return this;
    return AppPaperTheme(
      sheet: Color.lerp(sheet, other.sheet, t)!,
      sheetShade: Color.lerp(sheetShade, other.sheetShade, t)!,
      edge: Color.lerp(edge, other.edge, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      shadowTint: Color.lerp(shadowTint, other.shadowTint, t)!,
    );
  }
}

// Convenient BuildContext helper
extension AppPaperContext on BuildContext {
  AppPaperTheme get paper => Theme.of(this).extension<AppPaperTheme>()!;
}
