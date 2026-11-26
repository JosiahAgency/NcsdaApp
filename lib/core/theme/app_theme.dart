import 'package:material_ui/material_ui.dart';
import 'package:ncsda_app/core/theme/app_paper.dart';

import 'typography.dart';

/// Eyeballed from the web screenshots - replace with the real tokens from the web CSS.
class AppColors {
  // Brand tokens
  static const navy = Color(0xFF0E2A57);
  static const navyLight = Color(0xFF8FB3EB);
  static const gold = Color(0xFFD4B87C);
  static const success = Color(0xFF1E6B4A);
  static const danger = Color(0xFFB3261E);
  static const dangerDark = Color(0xFFF2B8B5);

  // Light neutrals
  static const canvasLight = Color(0xFFF5F8F2);
  static const surfaceLight = Colors.white;
  static const inkLight = Color(0xFF14231F);
  static const mistLight = Color(0xFFC9D7EC);
  static const lineLight = Color(0xFFD9DED6);

  // Dark neutrals
  static const canvasDark = Color(0xFF0F1316);
  static const surfaceDark = Color(0xFF181D21);
  static const inkDark = Color(0xFFE6ECE8);
  static const mistDark = Color(0xFF21334F);
  static const lineDark = Color(0xFF2C343A);

  static const canvas = Color(0xFFF5F8F2);
  static const ink = Color(0xFF14231F);
  static const mist = Color(0xFFC9D7EC);
  static const line = Color(0xFFD9DED6);
}

ThemeData buildLightTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.navy,
    onPrimary: Colors.white,
    secondary: AppColors.gold,
    onSecondary: AppColors.navy,
    secondaryContainer: AppColors.mistLight,
    onSecondaryContainer: AppColors.navy,
    surface: AppColors.surfaceLight,
    onSurface: AppColors.inkLight,
    outline: AppColors.lineLight,
    error: AppColors.danger,
  );

  return _buildBaseTheme(
    baseTheme: ThemeData.light(),
    scheme: scheme,
    scaffoldBg: AppColors.canvasLight,
    paperTheme: AppPaperTheme.light,
  );
}

ThemeData buildDarkTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.gold,
    // Gold pops cleanly on dark surfaces
    onPrimary: AppColors.navy,
    secondary: AppColors.navyLight,
    onSecondary: AppColors.navy,
    secondaryContainer: AppColors.mistDark,
    onSecondaryContainer: AppColors.mistLight,
    surface: AppColors.surfaceDark,
    onSurface: AppColors.inkDark,
    outline: AppColors.lineDark,
    error: AppColors.dangerDark,
  );

  return _buildBaseTheme(
    baseTheme: ThemeData.dark(),
    scheme: scheme,
    scaffoldBg: AppColors.canvasDark,
    paperTheme: AppPaperTheme.dark,
  );
}

ThemeData _buildBaseTheme({
  required ThemeData baseTheme,
  required ColorScheme scheme,
  required Color scaffoldBg,
  required AppPaperTheme paperTheme,
}) {
  final baseText = baseTheme.textTheme.apply(
    fontFamily: kFontFamily,
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );

  final text = baseText.copyWith(
    headlineMedium: baseText.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w800),
    titleLarge: baseText.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
    titleMedium: baseText.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    bodyLarge: baseText.bodyLarge?.copyWith(fontSize: 16, height: 1.4),
    bodyMedium: baseText.bodyMedium?.copyWith(fontSize: 14, height: 1.4),
    labelLarge: baseText.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
  );

  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  return ThemeData(
    useMaterial3: true,
    brightness: scheme.brightness,
    fontFamily: kFontFamily,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffoldBg,
    textTheme: text,
    extensions: [paperTheme],
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: buttonShape,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: buttonShape,
        side: BorderSide(color: scheme.primary, width: 1.5),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: text.labelLarge),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      backgroundColor: scheme.surface,
      indicatorColor: scheme.secondaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
