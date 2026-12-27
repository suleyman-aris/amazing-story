import 'cefr_level.dart';

/// "Çok kolay" / "Çok zor" after a story.
enum ReadingFeedback { tooEasy, tooHard }

/// Consecutive same-feedback count across finished stories.
/// Stored as a setting, e.g. "tooEasy:1".
class FeedbackStreak {
  const FeedbackStreak(this.kind, this.count);

  static const empty = FeedbackStreak(null, 0);

  final ReadingFeedback? kind;
  final int count;

  String encode() => kind == null ? '' : '${kind!.name}:$count';

  static FeedbackStreak decode(String? s) {
    if (s == null || !s.contains(':')) return empty;
    final [name, n] = s.split(':');
    final kind = ReadingFeedback.values.where((f) => f.name == name);
    final count = int.tryParse(n);
    if (kind.isEmpty || count == null) return empty;
    return FeedbackStreak(kind.first, count);
  }
}

class FeedbackDecision {
  const FeedbackDecision(this.streak, this.newLevel);

  final FeedbackStreak streak;

  /// Non-null when the level should change.
  final CefrLevel? newLevel;
}

/// PRD §4: [threshold] "too easy" in a row → one level up, [threshold]
/// "too hard" in a row → one level down. A story finished without
/// feedback breaks the streak. The streak restarts after a change.
FeedbackDecision applyFeedback({
  required FeedbackStreak streak,
  required ReadingFeedback? feedback,
  required CefrLevel level,
  int threshold = 2,
}) {
  if (feedback == null) {
    return const FeedbackDecision(FeedbackStreak.empty, null);
  }
  final count = streak.kind == feedback ? streak.count + 1 : 1;
  if (count < threshold) {
    return FeedbackDecision(FeedbackStreak(feedback, count), null);
  }
  final step = feedback == ReadingFeedback.tooEasy ? 1 : -1;
  final i = (level.index + step).clamp(0, CefrLevel.values.length - 1);
  final next = CefrLevel.values[i];
  return FeedbackDecision(
    FeedbackStreak.empty,
    next == level ? null : next,
  );
}
