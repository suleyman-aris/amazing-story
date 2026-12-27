/// Levels used across the app (PRD §4). A2+ is the upper band of A2.
enum CefrLevel {
  a1('A1', 'Temel kalıpları ve günlük kelimeleri tanıyorsun.'),
  a2('A2', 'Basit, günlük konulardaki kısa metinleri anlıyorsun.'),
  a2plus('A2+', 'Günlük konularda rahatsın, daha uzun cümlelere hazırsın.'),
  b1('B1', 'Tanıdık konulardaki metinlerin ana fikrini rahatça anlıyorsun.'),
  b2('B2', 'Karmaşık metinleri büyük ölçüde anlıyorsun.'),
  c1('C1', 'Uzun ve zor metinleri ince anlamlarıyla birlikte anlıyorsun.');

  const CefrLevel(this.code, this.description);

  /// Stored in the DB and sent to Gemini, e.g. "A2+".
  final String code;
  final String description;

  static CefrLevel? fromCode(String code) {
    for (final level in values) {
      if (level.code == code) return level;
    }
    return null;
  }
}

/// Where a level change came from (level_history.source).
enum LevelSource { test, manual, feedback }
