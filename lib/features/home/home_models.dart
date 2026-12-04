/// A Sabbath's message: theme, scripture and speaker.
class SabbathMessage {
  const SabbathMessage({
    this.occasion,
    required this.theme,
    required this.scripture,
    required this.speaker,
  });

  /// Special-day tag, e.g. "Pathfinders Sabbath".
  final String? occasion;
  final String theme;
  final String scripture;
  final String speaker;
}

/// A theme for a year, quarter, or month.
class PeriodTheme {
  const PeriodTheme({
    required this.title,
    required this.scripture,
    this.ellenWhiteQuotation,
    this.description,
  });

  final String title;
  final String scripture;
  final String? ellenWhiteQuotation;
  final String? description;
}
