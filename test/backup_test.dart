import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/data/backup.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/level/level_repository.dart';
import 'package:hikaye_ingilizce/story/story.dart';
import 'package:hikaye_ingilizce/story/story_repository.dart';
import 'package:hikaye_ingilizce/theme/app_colors.dart';
import 'package:hikaye_ingilizce/words/word_state.dart';

void main() {
  late AppDatabase source;
  late AppDatabase target;

  Future<void> fill(AppDatabase db) async {
    final levels = LevelRepository(db);
    await levels.set(CefrLevel.b1, LevelSource.test);
    final repo =
        StoryRepository(db, levels, clock: () => DateTime(2026, 12, 16, 20));
    final story = Story.fromJsonString(
        File('assets/stories/sample_story.json').readAsStringSync());
    final id = await repo.addStory(story);
    await repo.addStory(story);
    await repo.finishStory(
        storyId: id,
        clickedLemmas: {'search', 'strange'},
        feedback: null,
        readSeconds: 90);
    await db.setSetting('tts_speed', '0.8');
    await db.setSetting('theme', 'light');
  }

  setUp(() async {
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory());
    await fill(source);
  });
  tearDown(() async {
    await source.close();
    await target.close();
  });

  test('export → import gives the same data, calendar included', () async {
    final raw = await BackupService(source).export();
    // Something already in the target is replaced, not merged.
    await target.setSetting('level', 'A1');

    expect(BackupService(target).inspect(raw),
        (stories: 2, words: 2, days: 1));
    await BackupService(target).import(raw);

    Future<List<Object>> dump(AppDatabase db) async => [
          ...await db.select(db.words).get(),
          ...await db.select(db.wordForms).get(),
          ...await db.select(db.stories).get(),
          ...await db.select(db.storyWords).get(),
          ...await db.select(db.readingDays).get(),
          ...await db.select(db.levelHistory).get(),
          ...await db.select(db.settings).get(),
        ];
    expect(await dump(target), await dump(source));
    expect(await target.getSetting('level'), 'B1');
    expect(await target.getSetting('tts_speed'), '0.8');
  });

  // Exported before the application id changed. The new app installs next to
  // the old one, so this file is the only way to carry the data over.
  test('a backup from the old application id is imported', () async {
    final raw =
        File('test/fixtures/old_app_format1.json').readAsStringSync();
    expect(await BackupService(target).import(raw),
        (stories: 1, words: 2, days: 1));
    expect(await target.getSetting('level'), 'B1');
    expect(await target.getSetting('tts_speed'), '0.8');
    expect([for (final w in await target.select(target.words).get()) w.lemma],
        unorderedEquals(['search', 'strange']));
  });

  test('the API key is never in a backup', () async {
    final raw = await BackupService(source).export();
    expect(raw.toLowerCase(), isNot(contains('api_key')));
  });

  test('bad files are refused and nothing changes', () async {
    await fill(target);
    final before = await target.select(target.stories).get();
    final b = BackupService(target);
    for (final raw in [
      'not json',
      '{"app":"other","format":1,"tables":{}}',
      '{"app":"hikaye_ingilizce","format":99,"tables":{}}',
      jsonEncode({
        'app': 'hikaye_ingilizce',
        'format': 1,
        'tables': {
          'stories': [
            {'id': 'x'},
          ],
        },
      }),
    ]) {
      await expectLater(b.import(raw), throwsA(isA<BackupException>()));
    }
    expect(await target.select(target.stories).get(), before);
  });

  test('file name has the date', () {
    expect(BackupService.fileName(DateTime(2026, 3, 5)),
        'hikaye_yedek_2026-03-05.json');
  });

  test('light theme switches every color, state colors included', () {
    AppColors.isLight = false;
    final dark = [AppColors.background, WordState.learned.color];
    AppColors.isLight = true;
    final light = [AppColors.background, WordState.learned.color];
    AppColors.isLight = false;
    expect(light[0], isNot(dark[0]));
    expect(light[1], isNot(dark[1]));
    expect(AppColors.onAmber, const Color(0xFF0F1220));
  });
}
