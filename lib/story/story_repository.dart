import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../data/database.dart';
import '../level/cefr_level.dart';
import '../level/level_feedback.dart';
import '../level/level_repository.dart';
import '../words/word_lifecycle.dart';
import 'story.dart';

/// What happened when a story was finished; shown on the summary.
class FinishSummary {
  FinishSummary({
    required this.clicked,
    required this.newlyLearned,
    required this.forgotten,
    required this.newLevel,
  });

  /// Words the user tapped, after the update.
  final List<Word> clicked;

  /// Words that became Learned with this story.
  final List<Word> newlyLearned;

  /// Learned/review words that were tapped again (back to learning).
  final List<String> forgotten;

  /// Set when "Çok kolay / Çok zor" feedback changed the level.
  final CefrLevel? newLevel;
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class StoryRepository {
  StoryRepository(this._db, this._levels,
      {this.lifecycle = const WordLifecycle(), DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LevelRepository _levels;
  final WordLifecycle lifecycle;
  final DateTime Function() _clock;

  static const _streakKey = 'feedback_streak';

  /// Bumped after every write (story added or finished), so screens
  /// kept alive in the tab bar know when to reload.
  final ValueNotifier<int> revision = ValueNotifier(0);

  Future<int> addStory(Story story) async {
    final id = await _db.into(_db.stories).insert(
          StoriesCompanion.insert(
            title: story.title,
            level: story.level,
            genre: story.genre,
            json: jsonEncode(story.toJson()),
            createdAt: Value(_clock()),
          ),
        );
    revision.value++;
    return id;
  }

  /// Oldest story that is ready and not read yet.
  Future<(StoryRow, Story)?> nextReady() async {
    final row = await (_db.select(_db.stories)
          ..where((s) => s.status.equals('ready'))
          ..orderBy([(s) => OrderingTerm.asc(s.id)])
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    return (row, Story.fromJsonString(row.json));
  }

  Future<int> countStories() async {
    final c = _db.stories.id.count();
    final q = _db.selectOnly(_db.stories)..addColumns([c]);
    return (await q.getSingle()).read(c) ?? 0;
  }

  /// Deletes ready (unread) stories where almost no word has a meaning:
  /// made before the generator required meanings, so tapping their
  /// words does nothing. The pool then makes new ones. Read stories are
  /// kept as history. Returns how many were removed.
  Future<int> removeBrokenReady({double minShare = 0.15}) async {
    final ready = await (_db.select(_db.stories)
          ..where((s) => s.status.equals('ready')))
        .get();
    final broken = [
      for (final row in ready)
        if (Story.fromJsonString(row.json).tappableShare < minShare) row.id,
    ];
    if (broken.isEmpty) return 0;
    await (_db.delete(_db.stories)..where((s) => s.id.isIn(broken))).go();
    revision.value++;
    return broken.length;
  }

  Future<int> countReady() async {
    final c = _db.stories.id.count();
    final q = _db.selectOnly(_db.stories)
      ..addColumns([c])
      ..where(_db.stories.status.equals('ready'));
    return (await q.getSingle()).read(c) ?? 0;
  }

  /// Genre of the newest story, to vary the next one.
  Future<String?> latestGenre() async {
    final row = await (_db.select(_db.stories)
          ..orderBy([(s) => OrderingTerm.desc(s.id)])
          ..limit(1))
        .getSingleOrNull();
    return row?.genre;
  }

  /// Titles of the newest stories (read or not), newest first.
  Future<List<String>> recentTitles({int limit = 20}) async {
    final rows = await (_db.select(_db.stories)
          ..orderBy([(s) => OrderingTerm.desc(s.id)])
          ..limit(limit))
        .get();
    return [
      for (final t in rows.map((r) => r.title).toSet()) t,
    ];
  }

  /// Every tracked lemma (not to be offered as "new").
  Future<Set<String>> trackedLemmas() async =>
      (await _db.select(_db.words).get()).map((w) => w.lemma).toSet();

  /// Words the next story must contain (PRD §5).
  Future<PlacementPlan> planNextStory() async =>
      lifecycle.planNextStory(await _db.select(_db.words).get());

  /// "Bitirdim": the only place where word counters move (PRD §5).
  Future<FinishSummary> finishStory({
    required int storyId,
    required Set<String> clickedLemmas,
    required ReadingFeedback? feedback,
    required int readSeconds,
  }) async {
    final summary = await _db.transaction(() async {
      final now = _clock();
      final row = await (_db.select(_db.stories)
            ..where((s) => s.id.equals(storyId)))
          .getSingle();
      if (row.status == 'read') {
        throw StateError('Story $storyId was already finished');
      }
      final story = Story.fromJsonString(row.json);

      // What the story contained.
      final appeared = <String>{};
      final trLemmas = <String, String>{};
      final roles = <String, String>{};
      final forms = <String, Set<String>>{};
      for (final t in story.allTokens) {
        final lemma = t.lemma;
        if (lemma == null) continue;
        appeared.add(lemma);
        if (t.trLemma != null) trLemmas.putIfAbsent(lemma, () => t.trLemma!);
        if (t.isTarget) roles.putIfAbsent(lemma, () => t.role);
        forms.putIfAbsent(lemma, () => {}).add(t.surface.toLowerCase());
      }
      final clicked = clickedLemmas.intersection(appeared);

      // 1) Mark the story as read.
      await (_db.update(_db.stories)..where((s) => s.id.equals(storyId)))
          .write(StoriesCompanion(
        status: const Value('read'),
        finishedAt: Value(now),
        readSeconds: Value(readSeconds),
        feedback: Value(feedback?.name),
      ));
      final finishedCount = await _finishedCount();

      // 2) Word lifecycle.
      final words = {
        for (final w in await _db.select(_db.words).get()) w.lemma: w,
      };
      final result = lifecycle.applyFinishedStory(
        words: words,
        appeared: appeared,
        clicked: clicked,
        trLemmas: trLemmas,
        storyId: storyId,
        finishedCount: finishedCount,
        now: now,
      );
      for (final w in result.changed) {
        await _db.into(_db.words).insertOnConflictUpdate(w);
        words[w.lemma] = w;
      }

      // 3) Seen forms of tracked words, and which words were in the story.
      for (final lemma in appeared) {
        if (words.containsKey(lemma)) {
          for (final surface in forms[lemma]!) {
            await _db.into(_db.wordForms).insert(
                  WordFormsCompanion.insert(lemma: lemma, surface: surface),
                  mode: InsertMode.insertOrIgnore,
                );
          }
        }
        await _db.into(_db.storyWords).insertOnConflictUpdate(
              StoryWordsCompanion.insert(
                storyId: storyId,
                lemma: lemma,
                role: Value(roles[lemma] ?? ''),
                clicked: Value(clicked.contains(lemma)),
              ),
            );
      }

      // 4) Calendar day (local date, PRD §8).
      final key = dayKey(now);
      final day = await (_db.select(_db.readingDays)
            ..where((d) => d.date.equals(key)))
          .getSingleOrNull();
      await _db.into(_db.readingDays).insertOnConflictUpdate(
            ReadingDaysCompanion.insert(
              date: key,
              storiesFinished: Value((day?.storiesFinished ?? 0) + 1),
              wordsClicked: Value((day?.wordsClicked ?? 0) + clicked.length),
            ),
          );

      // 5) Level feedback.
      CefrLevel? newLevel;
      final level = await _levels.current();
      if (level != null) {
        final decision = applyFeedback(
          streak: FeedbackStreak.decode(await _db.getSetting(_streakKey)),
          feedback: feedback,
          level: level,
        );
        await _db.setSetting(_streakKey, decision.streak.encode());
        if (decision.newLevel != null) {
          newLevel = decision.newLevel;
          await _levels.set(newLevel!, LevelSource.feedback);
        }
      }

      return FinishSummary(
        clicked: [for (final l in clicked) words[l]!],
        newlyLearned: [for (final l in result.newlyLearned) words[l]!],
        forgotten: result.forgotten,
        newLevel: newLevel,
      );
    });
    revision.value++;
    return summary;
  }

  Future<int> _finishedCount() async {
    final c = _db.stories.id.count();
    final q = _db.selectOnly(_db.stories)
      ..addColumns([c])
      ..where(_db.stories.status.equals('read'));
    return (await q.getSingle()).read(c) ?? 0;
  }
}
