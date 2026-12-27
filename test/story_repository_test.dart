import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/level/level_feedback.dart';
import 'package:hikaye_ingilizce/level/level_repository.dart';
import 'package:hikaye_ingilizce/story/story.dart';
import 'package:hikaye_ingilizce/story/story_repository.dart';

void main() {
  late AppDatabase db;
  late LevelRepository levels;
  late StoryRepository repo;
  late Story sample;
  var now = DateTime(2026, 12, 16, 21, 30);

  setUpAll(() {
    sample = Story.fromJsonString(
      File('assets/stories/sample_story.json').readAsStringSync(),
    );
  });

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    levels = LevelRepository(db);
    repo = StoryRepository(db, levels, clock: () => now);
    await levels.set(CefrLevel.a2plus, LevelSource.test);
  });
  tearDown(() => db.close());

  Future<FinishSummary> readSample({
    Set<String> clicked = const {},
    ReadingFeedback? feedback,
  }) async {
    final id = await repo.addStory(sample);
    return repo.finishStory(
      storyId: id,
      clickedLemmas: clicked,
      feedback: feedback,
      readSeconds: 120,
    );
  }

  test('finishing saves clicks, story, forms and the calendar day', () async {
    final s = await readSample(clicked: {'search', 'strange', 'notInStory'});

    expect(s.clicked.map((w) => w.lemma), unorderedEquals(['search', 'strange']));
    final words = await db.select(db.words).get();
    expect(words.map((w) => w.lemma), unorderedEquals(['search', 'strange']));
    expect(words.every((w) => w.state == 'learning'), isTrue);
    expect(words.firstWhere((w) => w.lemma == 'search').trLemma, 'aramak');

    final forms = await db.select(db.wordForms).get();
    expect(forms.map((f) => '${f.lemma}:${f.surface}'),
        containsAll(['search:searched', 'strange:strange']));

    final story = await db.select(db.stories).getSingle();
    expect(story.status, 'read');
    expect(story.readSeconds, 120);
    expect(story.finishedAt, now);

    final sw = await db.select(db.storyWords).get();
    expect(sw.firstWhere((x) => x.lemma == 'search').clicked, isTrue);
    expect(sw.firstWhere((x) => x.lemma == 'search').role, 'new');
    expect(sw.firstWhere((x) => x.lemma == 'house').clicked, isFalse);

    final day = await db.select(db.readingDays).getSingle();
    expect(day.date, '2026-12-16');
    expect(day.storiesFinished, 1);
    expect(day.wordsClicked, 2);
  });

  test('word becomes learned after 2 finished stories without a click',
      () async {
    await readSample(clicked: {'search'});
    await readSample();
    var w = await (db.select(db.words)..where((w) => w.lemma.equals('search')))
        .getSingle();
    expect(w.state, 'reinforcing');

    final s = await readSample();
    expect(s.newlyLearned.map((w) => w.lemma), ['search']);
    w = await (db.select(db.words)..where((w) => w.lemma.equals('search')))
        .getSingle();
    expect(w.state, 'learned');
    expect(w.learnedAtStoryCount, 3);
  });

  test('stories that are not finished change nothing', () async {
    await readSample(clicked: {'search'});
    await repo.addStory(sample); // generated, never read
    await repo.addStory(sample);
    final w = await db.select(db.words).getSingle();
    expect(w.state, 'learning');
    expect(w.appearancesSinceClick, 0);
    expect((await repo.nextReady())!.$1.status, 'ready');
  });

  test('a story cannot be finished twice', () async {
    final id = await repo.addStory(sample);
    await repo.finishStory(
        storyId: id, clickedLemmas: {}, feedback: null, readSeconds: 1);
    expect(
      () => repo.finishStory(
          storyId: id, clickedLemmas: {}, feedback: null, readSeconds: 1),
      throwsStateError,
    );
  });

  test('two "too easy" in a row raise the level', () async {
    var s = await readSample(feedback: ReadingFeedback.tooEasy);
    expect(s.newLevel, isNull);
    s = await readSample(feedback: ReadingFeedback.tooEasy);
    expect(s.newLevel, CefrLevel.b1);
    expect(await levels.current(), CefrLevel.b1);
    final last = (await db.select(db.levelHistory).get()).last;
    expect(last.source, 'feedback');
  });

  test('reading days add up and split at local midnight', () async {
    await readSample(clicked: {'search'});
    await readSample(clicked: {'shiny'});
    now = DateTime(2026, 12, 17, 0, 5);
    await readSample();
    final days = await db.select(db.readingDays).get();
    expect(days.map((d) => '${d.date}/${d.storiesFinished}/${d.wordsClicked}'),
        ['2026-12-16/2/2', '2026-12-17/1/0']);
    now = DateTime(2026, 12, 16, 21, 30);
  });

  test('next story plan contains the words being learned', () async {
    await readSample(clicked: {'search', 'shiny'});
    final plan = await repo.planNextStory();
    expect(plan.reinforce, unorderedEquals(['search', 'shiny']));
    expect(plan.review, isEmpty);
  });

  test('ready stories without meanings are removed, others kept', () async {
    final broken = Story(
      title: 'Old',
      level: 'A2',
      genre: 'daily',
      paragraphs: [
        [for (final w in 'one two three four five'.split(' ')) StoryToken(surface: w)],
      ],
    );
    final good = await repo.addStory(sample);
    final bad = await repo.addStory(broken);
    final readBad = await repo.addStory(broken);
    await repo.finishStory(
        storyId: readBad, clickedLemmas: {}, feedback: null, readSeconds: 1);

    expect(await repo.removeBrokenReady(), 1);
    final ids = (await db.select(db.stories).get()).map((s) => s.id);
    expect(ids, containsAll([good, readBad]));
    expect(ids, isNot(contains(bad)));
    expect(await repo.removeBrokenReady(), 0);
  });
}
