import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/level/level_feedback.dart';

void main() {
  const easy = ReadingFeedback.tooEasy;
  const hard = ReadingFeedback.tooHard;

  FeedbackDecision run(List<ReadingFeedback?> list, CefrLevel level) {
    var streak = FeedbackStreak.empty;
    late FeedbackDecision d;
    for (final f in list) {
      d = applyFeedback(streak: streak, feedback: f, level: level);
      streak = d.streak;
    }
    return d;
  }

  test('two "too easy" in a row → one level up', () {
    expect(run([easy, easy], CefrLevel.a2plus).newLevel, CefrLevel.b1);
  });

  test('two "too hard" in a row → one level down', () {
    expect(run([hard, hard], CefrLevel.a2plus).newLevel, CefrLevel.a2);
  });

  test('one is not enough', () {
    expect(run([easy], CefrLevel.a2).newLevel, isNull);
  });

  test('a different answer or no answer breaks the streak', () {
    expect(run([easy, hard], CefrLevel.a2).newLevel, isNull);
    expect(run([easy, null, easy], CefrLevel.a2).newLevel, isNull);
  });

  test('streak restarts after a change', () {
    final d = run([easy, easy], CefrLevel.a2);
    expect(d.streak.count, 0);
    expect(
      applyFeedback(streak: d.streak, feedback: easy, level: CefrLevel.a2plus)
          .newLevel,
      isNull,
    );
  });

  test('cannot go above C1 or below A1', () {
    expect(run([easy, easy], CefrLevel.c1).newLevel, isNull);
    expect(run([hard, hard], CefrLevel.a1).newLevel, isNull);
  });

  test('streak survives encode/decode', () {
    const s = FeedbackStreak(easy, 1);
    final back = FeedbackStreak.decode(s.encode());
    expect(back.kind, easy);
    expect(back.count, 1);
    expect(FeedbackStreak.decode('').kind, isNull);
    expect(FeedbackStreak.decode('garbage:x').kind, isNull);
  });
}
