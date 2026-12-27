import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/words/word_lifecycle.dart';

/// Runs finished stories one after another, like the app does.
class Sim {
  final lc = const WordLifecycle();
  final words = <String, Word>{};
  int finished = 0;

  LifecycleResult finish({
    Set<String> appeared = const {},
    Set<String> clicked = const {},
  }) {
    finished++;
    final r = lc.applyFinishedStory(
      words: words,
      appeared: {...appeared, ...clicked},
      clicked: clicked,
      trLemmas: const {'build': 'inşa etmek'},
      storyId: finished,
      finishedCount: finished,
      now: DateTime(2026, 12, 1).add(Duration(days: finished)),
    );
    for (final w in r.changed) {
      words[w.lemma] = w;
    }
    return r;
  }

  String state(String lemma) => words[lemma]!.state;
}

void main() {
  test('first click adds the word as learning', () {
    final s = Sim()..finish(clicked: {'build'});
    final w = s.words['build']!;
    expect(w.state, 'learning');
    expect(w.clickCount, 1);
    expect(w.trLemma, 'inşa etmek');
    expect(w.lastClickedStoryId, 1);
  });

  test('full path: learning → reinforcing → learned → review → learned for good',
      () {
    final s = Sim()..finish(clicked: {'build'}); // story 1
    s.finish(appeared: {'build'}); // 2: seen, not clicked
    expect(s.state('build'), 'reinforcing');

    final r = s.finish(appeared: {'build'}); // 3: 2nd time in a row
    expect(s.state('build'), 'learned');
    expect(r.newlyLearned, ['build']);
    expect(s.words['build']!.learnedAtStoryCount, 3);
    expect(s.words['build']!.learnedAt, isNotNull);

    s.finish(); // 4
    s.finish(); // 5
    expect(s.state('build'), 'learned');
    s.finish(); // 6: 3 finished stories after learning → review is due
    expect(s.state('build'), 'review');

    s.finish(); // 7: not in the story → waits as review
    expect(s.state('build'), 'review');

    s.finish(appeared: {'build'}); // 8: seen, not clicked → learned for good
    expect(s.state('build'), 'learned');
    expect(s.words['build']!.reviewDone, isTrue);

    for (var i = 0; i < 10; i++) {
      s.finish();
    }
    expect(s.state('build'), 'learned', reason: 'no second review');
  });

  test('stories without the word do not move the counter', () {
    final s = Sim()..finish(clicked: {'build'});
    s.finish(appeared: {'other'});
    s.finish();
    expect(s.state('build'), 'learning');
    expect(s.words['build']!.appearancesSinceClick, 0);
  });

  test('clicking again while reinforcing resets the counter', () {
    final s = Sim()..finish(clicked: {'build'});
    s.finish(appeared: {'build'});
    expect(s.words['build']!.appearancesSinceClick, 1);

    s.finish(clicked: {'build'});
    expect(s.state('build'), 'reinforcing');
    expect(s.words['build']!.appearancesSinceClick, 0);
    expect(s.words['build']!.clickCount, 2);

    s.finish(appeared: {'build'});
    expect(s.state('build'), 'reinforcing', reason: 'needs 2 in a row again');
    s.finish(appeared: {'build'});
    expect(s.state('build'), 'learned');
  });

  test('clicking a review word sends it back to learning', () {
    final s = Sim()..finish(clicked: {'build'});
    s.finish(appeared: {'build'});
    s.finish(appeared: {'build'});
    s.finish();
    s.finish();
    s.finish();
    expect(s.state('build'), 'review');

    final r = s.finish(clicked: {'build'});
    expect(s.state('build'), 'learning');
    expect(r.forgotten, ['build']);
    expect(s.words['build']!.learnedAtStoryCount, isNull);
    expect(s.words['build']!.reviewDone, isFalse);
  });

  test('clicking a learned word also sends it back to learning', () {
    final s = Sim()..finish(clicked: {'build'});
    s.finish(appeared: {'build'});
    s.finish(appeared: {'build'});
    expect(s.state('build'), 'learned');

    s.finish(clicked: {'build'});
    expect(s.state('build'), 'learning');
    s.finish();
    s.finish();
    s.finish();
    expect(s.state('build'), 'learning', reason: 'no review while learning');
  });

  test('untracked words that only appear are not added', () {
    final s = Sim()..finish(appeared: {'house', 'key'});
    expect(s.words, isEmpty);
  });

  group('next story placement', () {
    Word w(String lemma, String state, {int seen = 0, int day = 1}) => Word(
          lemma: lemma,
          trLemma: '',
          state: state,
          clickCount: 1,
          appearancesSinceClick: seen,
          firstSeenAt: DateTime(2026, 12, day),
          reviewDone: false,
        );

    test('review first, then reinforcing, then learning; max 5', () {
      final plan = const WordLifecycle().planNextStory([
        w('a', 'learning', day: 1),
        w('b', 'learned'),
        w('c', 'reinforcing', seen: 1),
        w('d', 'review'),
        w('e', 'learning', day: 2),
        w('f', 'reinforcing', seen: 0),
        w('g', 'learning', day: 3),
        w('h', 'review'),
      ]);
      expect(plan.review, ['d', 'h']);
      expect(plan.reinforce, ['c', 'f', 'a']);
      expect(plan.requiredLemmas.length, 5);
      expect(plan.newWordCount, 4);
    });

    test('learned words are never placed on purpose', () {
      final plan = const WordLifecycle()
          .planNextStory([w('a', 'learned'), w('b', 'learned')]);
      expect(plan.requiredLemmas, isEmpty);
    });
  });
}
