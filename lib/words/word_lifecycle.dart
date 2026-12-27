import 'package:drift/drift.dart' show Value;

import '../data/database.dart';
import 'word_state.dart';

/// Core word logic (PRD §5). Pure functions over [Word] rows so it can
/// be unit tested without a database.
///
/// States:
/// - learning:    clicked, not yet seen again in a finished story
/// - reinforcing: seen again; [Word.appearancesSinceClick] counts the
///                finished stories in a row where it appeared unclicked
/// - learned:     [learnAfter] such stories in a row. After [reviewAfter]
///                more finished stories it becomes review.
/// - review:      placed again. Clicked → learning; not clicked →
///                learned for good ([Word.reviewDone]).
///
/// Only stories finished with "Bitirdim" call this, so unread stories
/// never move a counter.
class WordLifecycle {
  const WordLifecycle({this.learnAfter = 2, this.reviewAfter = 3});

  final int learnAfter;
  final int reviewAfter;

  /// Applies one finished story.
  ///
  /// [words]: every tracked word (all rows of `words`).
  /// [appeared]: lemmas of tappable words in the story.
  /// [clicked]: lemmas the user tapped (a subset of [appeared]).
  /// [finishedCount]: finished stories in total, including this one.
  LifecycleResult applyFinishedStory({
    required Map<String, Word> words,
    required Set<String> appeared,
    required Set<String> clicked,
    required Map<String, String> trLemmas,
    required int storyId,
    required int finishedCount,
    required DateTime now,
  }) {
    final changed = <String, Word>{};
    final newlyLearned = <String>[];
    final forgotten = <String>[];

    // 1) Clicked words: added, or their counter reset.
    for (final lemma in clicked) {
      final w = words[lemma];
      if (w == null) {
        changed[lemma] = Word(
          lemma: lemma,
          trLemma: trLemmas[lemma] ?? '',
          state: WordState.learning.name,
          clickCount: 1,
          lastClickedStoryId: storyId,
          appearancesSinceClick: 0,
          learnedAtStoryCount: null,
          firstSeenAt: now,
          learnedAt: null,
          reviewDone: false,
        );
        continue;
      }
      final state = WordState.fromName(w.state);
      final wasKnown = state == WordState.learned || state == WordState.review;
      if (wasKnown) forgotten.add(lemma);
      changed[lemma] = w.copyWith(
        state: wasKnown ? WordState.learning.name : w.state,
        clickCount: w.clickCount + 1,
        lastClickedStoryId: Value(storyId),
        appearancesSinceClick: 0,
        learnedAtStoryCount: const Value(null),
        learnedAt: const Value(null),
        reviewDone: false,
      );
    }

    // 2) Words that appeared but were not clicked move forward.
    for (final lemma in appeared.difference(clicked)) {
      final w = words[lemma];
      if (w == null) continue;
      switch (WordState.fromName(w.state)) {
        case WordState.learning:
        case WordState.reinforcing:
          final n = w.appearancesSinceClick + 1;
          if (n >= learnAfter) {
            newlyLearned.add(lemma);
            changed[lemma] = w.copyWith(
              state: WordState.learned.name,
              appearancesSinceClick: n,
              learnedAtStoryCount: Value(finishedCount),
              learnedAt: Value(now),
            );
          } else {
            changed[lemma] = w.copyWith(
              state: WordState.reinforcing.name,
              appearancesSinceClick: n,
            );
          }
        case WordState.review:
          changed[lemma] = w.copyWith(
            state: WordState.learned.name,
            reviewDone: true,
          );
        case WordState.learned:
          break; // seen naturally; nothing to do
      }
    }

    // 3) Learned words whose review is due become review.
    for (final w in words.values) {
      final current = changed[w.lemma] ?? w;
      final at = current.learnedAtStoryCount;
      if (current.state == WordState.learned.name &&
          !current.reviewDone &&
          at != null &&
          finishedCount - at >= reviewAfter) {
        changed[w.lemma] = current.copyWith(state: WordState.review.name);
      }
    }

    return LifecycleResult(
      changed: changed.values.toList(),
      newlyLearned: newlyLearned,
      forgotten: forgotten,
    );
  }

  /// Which tracked words the next story must contain (PRD §5):
  /// review words first, then reinforcing, then learning; at most
  /// [maxRepeat] in total. New words are picked by the story generator.
  PlacementPlan planNextStory(Iterable<Word> words,
      {int maxRepeat = 5, int newWords = 4}) {
    int rank(Word w) => switch (WordState.fromName(w.state)) {
          WordState.review => 0,
          WordState.reinforcing => 1,
          WordState.learning => 2,
          WordState.learned => 3,
        };
    final candidates = words.where((w) => rank(w) < 3).toList()
      ..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        if (r != 0) return r;
        // Closest to the next step first, then the oldest.
        final c = b.appearancesSinceClick.compareTo(a.appearancesSinceClick);
        if (c != 0) return c;
        return a.firstSeenAt.compareTo(b.firstSeenAt);
      });
    final picked = candidates.take(maxRepeat).toList();
    return PlacementPlan(
      review: [
        for (final w in picked)
          if (w.state == WordState.review.name) w.lemma,
      ],
      reinforce: [
        for (final w in picked)
          if (w.state != WordState.review.name) w.lemma,
      ],
      newWordCount: newWords,
    );
  }
}

class LifecycleResult {
  LifecycleResult({
    required this.changed,
    required this.newlyLearned,
    required this.forgotten,
  });

  /// Rows to upsert.
  final List<Word> changed;

  /// Lemmas that became Learned in this story.
  final List<String> newlyLearned;

  /// Learned/review lemmas that were clicked again (back to learning).
  final List<String> forgotten;
}

class PlacementPlan {
  PlacementPlan({
    required this.review,
    required this.reinforce,
    required this.newWordCount,
  });

  final List<String> review;
  final List<String> reinforce;
  final int newWordCount;

  List<String> get requiredLemmas => [...review, ...reinforce];
}
