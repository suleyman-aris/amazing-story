import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/gemini/gemini_client.dart';
import 'package:hikaye_ingilizce/gemini/story_prompt.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/level/level_repository.dart';
import 'package:hikaye_ingilizce/story/story.dart';
import 'package:hikaye_ingilizce/story/story_pool.dart';
import 'package:hikaye_ingilizce/story/story_repository.dart';

class FakeSource implements StorySource {
  FakeSource(this.story);

  final Story story;
  final requests = <StoryRequest>[];
  GeminiException? failWith;

  @override
  Future<Story> generate(StoryRequest request) async {
    requests.add(request);
    if (failWith != null) throw failWith!;
    return Story(
      title: story.title,
      level: request.level.code,
      genre: request.genre,
      paragraphs: story.paragraphs,
    );
  }
}

void main() {
  late AppDatabase db;
  late StoryRepository repo;
  late LevelRepository levels;
  late FakeSource source;
  late StoryPool pool;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    levels = LevelRepository(db);
    repo = StoryRepository(db, levels);
    await levels.set(CefrLevel.b1, LevelSource.test);
    source = FakeSource(Story.fromJsonString(
        File('assets/stories/sample_story.json').readAsStringSync()));
    pool = StoryPool(
        repo: repo, levels: levels, source: source, random: Random(1));
  });
  tearDown(() => db.close());

  test('keeps 2 unread stories and never writes a third', () async {
    await pool.fill();
    expect(await repo.countReady(), 2);
    await pool.fill();
    expect(source.requests.length, 2, reason: 'two unread stories are enough');
    expect(pool.added, 2);
    expect(pool.generating, isFalse);
    expect(pool.lastError, isNull);
  });

  test('requests use the level, the plan and vary the genre', () async {
    final id = await repo.addStory(source.story);
    await repo.finishStory(
        storyId: id,
        clickedLemmas: {'search'},
        feedback: null,
        readSeconds: 60);

    await pool.generateOne();
    final r = source.requests.single;
    expect(r.level, CefrLevel.b1);
    expect(r.reinforce, ['search']);
    expect(r.avoidAsNew, contains('search'));
    expect(r.genre, isNot('mystery'), reason: 'last story was mystery');
  });

  test('an error stops filling and is exposed for the UI', () async {
    source.failWith = GeminiException(GeminiErrorKind.quota);
    await pool.fill();
    expect(pool.lastError, GeminiErrorKind.quota);
    expect(source.requests.length, 1);
    expect(await repo.countReady(), 0);

    source.failWith = null;
    await pool.fill();
    expect(pool.lastError, isNull);
    expect(await repo.countReady(), 2);
  });

  test('a second call while generating is ignored', () async {
    final a = pool.fill();
    final b = pool.generateOne();
    await Future.wait([a, b]);
    expect(await repo.countReady(), 2);
  });
}
