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

/// The theme of a quarter or a month.
class PeriodTheme {
  const PeriodTheme({required this.title, required this.scripture, required this.blurb});

  final String title;
  final String scripture;
  final String blurb;
}
