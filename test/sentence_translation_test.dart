import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/audio/tts_service.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/gemini/story_prompt.dart';
import 'package:hikaye_ingilizce/gemini/story_validator.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/screens/reading/reading_screen.dart';
import 'package:hikaye_ingilizce/services.dart';
import 'package:hikaye_ingilizce/story/story.dart';

/// The sample story with one translation per sentence ("tr" = "TR p.s").
Map<String, dynamic> translatedSampleJson() {
  final j = jsonDecode(File('assets/stories/sample_story.json').readAsStringSync())
      as Map<String, dynamic>;
  final story = Story.fromJson(j);
  j['translations'] = [
    for (var p = 0; p < story.paragraphs.length; p++)
      [
        for (var s = 0; s < story.sentenceRanges(p).length; s++)
          {
            'tr': 'TR $p.$s',
            'chunks': [
              {'en': 'part one', 'tr': 'birinci parça'},
              {'en': 'part two', 'tr': 'ikinci parça'},
            ],
          },
      ],
  ];
  return j;
}

void main() {
  test('sentences split at . ! ? and keep a closing quote', () {
    StoryToken w(String s) => StoryToken(surface: s);
    final tokens = [
      for (final s in ['“', 'Hi', '!', '”', 'she', 'said', '.', 'Then', 'go'])
        w(s),
    ];
    expect(Story.sentenceRangesOf(tokens), [(0, 3), (4, 6), (7, 8)]);
  });

  test('translations are kept only when there is one per sentence', () {
    final j = translatedSampleJson();
    final story = Story.fromJson(j);
    expect(story.hasTranslations, isTrue);
    expect(story.translationOf(1, 0)!.tr, 'TR 1.0');
    expect(story.translationOf(1, 0)!.chunks, hasLength(2));

    (j['translations'] as List)[0] = [
      {'tr': 'only one', 'chunks': []},
    ];
    final partial = Story.fromJson(j);
    expect(partial.translations[0], isEmpty, reason: 'count mismatch');
    expect(partial.translations[1], isNotEmpty);

    // Round trip through the database JSON.
    final again = Story.fromJson(partial.toJson());
    expect(again.translationOf(1, 0)!.tr, 'TR 1.0');
  });

  test('a story without translations still validates', () {
    final r = StoryRequest(
        level: CefrLevel.a2plus, genre: 'mystery', review: [], reinforce: []);
    final raw = jsonDecode(File('assets/stories/sample_story.json')
        .readAsStringSync()) as Map<String, dynamic>;
    expect(validateStory(jsonEncode(raw), r).hasTranslations, isFalse);
    expect(
        validateStory(jsonEncode(translatedSampleJson()), r).hasTranslations,
        isTrue);
  });

  test('the prompt and schema ask for translations', () {
    final p = buildStoryPrompt(StoryRequest(
        level: CefrLevel.a2, genre: 'daily', review: [], reinforce: []));
    expect(p, contains('"translations"'));
    expect(storyJsonSchema['required'], contains('translations'));
  });

  group('reading screen', () {
    setUpAll(() {
      db = AppDatabase(NativeDatabase.memory());
      tts = TtsService();
    });

    testWidgets('long press opens the sentence, ‹ › and close work',
        (t) async {
      await t.binding.setSurfaceSize(const Size(400, 900));
      final story = Story.fromJson(translatedSampleJson());
      await t.pumpWidget(MaterialApp(home: ReadingScreen(story: story)));
      await t.pump();
      expect(find.text('TÜRKÇESİ'), findsNothing);

      final firstWords =
          Story.joinTokens(story.paragraphs[0].take(3).toList());
      await t.longPress(
          find.textContaining(firstWords, findRichText: true).first);
      await t.pumpAndSettle();
      expect(find.text('TÜRKÇESİ'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^TR 0\.\d$')), findsOneWidget);
      expect(find.text('PARÇA PARÇA'), findsOneWidget);

      final before = (t.widget<Text>(find.textContaining(RegExp(r'^TR \d\.\d$'))))
          .data!;
      await t.tap(find.byTooltip('Sonraki cümle'));
      await t.pumpAndSettle();
      final after = (t.widget<Text>(find.textContaining(RegExp(r'^TR \d\.\d$'))))
          .data!;
      expect(after, isNot(before));

      await t.tap(find.byTooltip('Kapat'));
      await t.pumpAndSettle();
      expect(find.text('TÜRKÇESİ'), findsNothing);
    });

    testWidgets('an older story without translations says so', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 900));
      final story = Story.fromJsonString(
          File('assets/stories/sample_story.json').readAsStringSync());
      await t.pumpWidget(MaterialApp(home: ReadingScreen(story: story)));
      await t.pump();
      final firstWords =
          Story.joinTokens(story.paragraphs[0].take(3).toList());
      await t.longPress(
          find.textContaining(firstWords, findRichText: true).first);
      await t.pump();
      expect(find.textContaining('cümle çevirisi yok'), findsOneWidget);
      expect(find.text('TÜRKÇESİ'), findsNothing);
    });
  });
}
