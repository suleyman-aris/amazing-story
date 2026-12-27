import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/audio/tts_service.dart';
import 'package:hikaye_ingilizce/data/app_queries.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/level/level_repository.dart';
import 'package:hikaye_ingilizce/progress/progress_math.dart';
import 'package:hikaye_ingilizce/story/story.dart';
import 'package:hikaye_ingilizce/story/story_repository.dart';

void main() {
  group('streaks', () {
    final now = DateTime(2026, 12, 16, 22);

    test('counts back from today', () {
      final s = computeStreaks(
          {'2026-12-14', '2026-12-15', '2026-12-16'}, now);
      expect(s, (current: 3, longest: 3));
    });

    test('today not studied yet keeps yesterday\'s streak', () {
      expect(computeStreaks({'2026-12-14', '2026-12-15'}, now).current, 2);
    });

    test('a skipped day resets current, keeps longest', () {
      final s = computeStreaks(
          {'2026-12-01', '2026-12-02', '2026-12-03', '2026-12-14'}, now);
      expect(s, (current: 0, longest: 3));
    });

    test('runs across month ends', () {
      final s = computeStreaks(
          {'2026-11-30', '2026-12-01'}, DateTime(2026, 12, 1, 9));
      expect(s, (current: 2, longest: 2));
    });

    test('empty', () {
      expect(computeStreaks({}, now), (current: 0, longest: 0));
    });
  });

  test('weekly learned: 6 Monday weeks, current week last', () {
    final now = DateTime(2026, 12, 16); // Wednesday
    final weeks = weeklyLearned([
      DateTime(2026, 12, 14, 8), // this week (Monday)
      DateTime(2026, 12, 16),
      DateTime(2026, 12, 13), // Sunday: last week
      DateTime(2026, 10, 1), // too old
    ], now);
    expect(weeks, hasLength(6));
    expect(weeks.last.start, DateTime(2026, 12, 14));
    expect(weeks.first.start, DateTime(2026, 11, 9));
    expect(weeks.map((w) => w.count), [0, 0, 0, 0, 1, 2]);
  });

  test('month grid starts on Monday and fills whole weeks', () {
    final cells = monthGrid(2026, 12); // 1 Dec 2026 is a Tuesday
    expect(cells.first, isNull);
    expect(cells[1], DateTime(2026, 12, 1));
    expect(cells.length % 7, 0);
    expect(cells.whereType<DateTime>().length, 31);
  });

  test('formatDuration', () {
    expect(formatDuration(90), '2 dk');
    expect(formatDuration(3600), '1 sa');
    expect(formatDuration(3900), '1 sa 5 dk');
  });

  test('English voice is picked over the Turkish default', () {
    final v = pickEnglishVoice([
      (name: 'Microsoft Tolga', locale: 'tr-TR'),
      (name: 'Microsoft David', locale: 'en-US'),
      (name: 'Google UK English Female', locale: 'en-GB'),
      (name: 'Google US English', locale: 'en-US'),
    ]);
    expect(v?.name, 'Google US English');
    expect(pickEnglishVoice([(name: 'Tolga', locale: 'tr-TR')]), isNull);
    expect(
      pickEnglishVoice([
        (name: 'en-us-x-iob-network', locale: 'en-US'),
        (name: 'en-us-x-iob-local', locale: 'en-US'),
      ])?.name,
      'en-us-x-iob-local',
    );
  });

  group('queries', () {
    late AppDatabase db;
    late StoryRepository repo;
    late AppQueries q;
    late Story sample;

    setUp(() async {
      sample = Story.fromJsonString(
          File('assets/stories/sample_story.json').readAsStringSync());
      db = AppDatabase(NativeDatabase.memory());
      final levels = LevelRepository(db);
      await levels.set(CefrLevel.a2plus, LevelSource.test);
      repo = StoryRepository(db, levels,
          clock: () => DateTime(2026, 12, 16, 20));
      q = AppQueries(db);
    });
    tearDown(() => db.close());

    test('words, stories, example sentence and totals after a story',
        () async {
      final changes = <int>[];
      repo.revision.addListener(() => changes.add(repo.revision.value));
      final id = await repo.addStory(sample);
      await repo.addStory(sample);
      await repo.finishStory(
        storyId: id,
        clickedLemmas: {'search'},
        feedback: null,
        readSeconds: 150,
      );
      expect(changes, [1, 2, 3]);

      final stories = await q.stories();
      expect(stories.read.map((s) => s.id), [id]);
      expect(stories.ready, hasLength(1));

      final words = await q.words();
      expect(words.single.word.lemma, 'search');
      expect(words.single.forms, contains('searched'));
      expect(words.single.storyCount, 1);

      final ex = await q.exampleFor('search');
      expect(ex, isNotNull);
      expect(ex!.tokens[ex.index].lemma, 'search');
      expect(ex.storyTitle, sample.title);

      expect(await q.readingTotals(), (stories: 1, seconds: 150));
      final days = await q.readingDays();
      expect(days['2026-12-16']?.storiesFinished, 1);
      expect(days['2026-12-16']?.wordsClicked, 1);
      expect(await q.levelHistory(), hasLength(1));
    });
  });
}
