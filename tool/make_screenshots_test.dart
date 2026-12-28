// Renders the README screenshots from the real screens with demo data.
// Run:  flutter test tool/make_screenshots_test.dart
// (kept out of test/ so the normal test run does not rewrite them;
// uses Windows system fonts for IPA and emoji)
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/audio/tts_service.dart';
import 'package:hikaye_ingilizce/data/app_queries.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/gemini/api_key_store.dart';
import 'package:hikaye_ingilizce/gemini/gemini_client.dart';
import 'package:hikaye_ingilizce/gemini/story_generator.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/level/level_repository.dart';
import 'package:hikaye_ingilizce/screens/home_shell.dart';
import 'package:hikaye_ingilizce/screens/reading/reading_screen.dart';
import 'package:hikaye_ingilizce/screens/reading/word_popup.dart';
import 'package:hikaye_ingilizce/services.dart';
import 'package:hikaye_ingilizce/story/story.dart';
import 'package:hikaye_ingilizce/story/story_pool.dart';
import 'package:hikaye_ingilizce/story/story_repository.dart';
import 'package:hikaye_ingilizce/theme/app_theme.dart';

const _size = Size(390, 844);
final _shot = GlobalKey();

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(Future.value(
        ByteData.sublistView(File(p).readAsBytesSync())));
  }
  await loader.load();
}

/// Sample story with a real translation for its first paragraph.
Story _story() {
  final j = jsonDecode(File('assets/stories/sample_story.json')
      .readAsStringSync()) as Map<String, dynamic>;
  j['translations'] = [
    [
      {
        'tr': "Emma her sabah saat sekizde evinden çıkardı.",
        'chunks': [
          {'en': 'Every morning', 'tr': 'her sabah'},
          {'en': 'Emma left her house', 'tr': 'Emma evinden çıkardı'},
          {'en': "at eight o'clock", 'tr': 'saat sekizde'},
        ],
      },
      {
        'tr': 'Ama pazartesi günü anahtarını bulamadı.',
        'chunks': [
          {'en': 'But on Monday', 'tr': 'ama pazartesi günü'},
          {'en': 'she could not find', 'tr': 'bulamadı'},
          {'en': 'her key', 'tr': 'anahtarını'},
        ],
      },
      {
        'tr': 'Mutfağı, yatak odasını, hatta bahçeyi bile aradı.',
        'chunks': [
          {'en': 'She searched the kitchen, the bedroom',
           'tr': 'mutfağı, yatak odasını aradı'},
          {'en': 'and even the garden', 'tr': 'hatta bahçeyi bile'},
        ],
      },
    ],
  ];
  return Story.fromJson(j);
}

Future<void> _seed(Story story) async {
  // ignore: invalid_use_of_visible_for_testing_member
  FlutterSecureStorage.setMockInitialValues({});
  db = AppDatabase(NativeDatabase.memory());
  levelRepo = LevelRepository(db);
  await levelRepo.set(CefrLevel.a2plus, LevelSource.test);
  final now = DateTime.now();
  var clock = now;
  storyRepo = StoryRepository(db, levelRepo, clock: () => clock);
  const clicks = [
    {'search', 'kitchen', 'strange'},
    {'neighbour', 'notice'},
    {'worried', 'search'},
    {'outside'},
    <String>{},
  ];
  for (var i = 0; i < clicks.length; i++) {
    clock = now.subtract(Duration(days: clicks.length - 1 - i));
    final id = await storyRepo.addStory(story);
    await storyRepo.finishStory(
        storyId: id,
        clickedLemmas: clicks[i],
        feedback: null,
        readSeconds: 150 + i * 20);
  }
  clock = now;
  // A full pool, so nothing is generated while rendering.
  await storyRepo.addStory(story);
  await storyRepo.addStory(story);
  queries = AppQueries(db);
  gemini = GeminiClient();
  apiKeys = ApiKeyStore(db);
  storyPool = StoryPool(
      repo: storyRepo,
      levels: levelRepo,
      source: StoryGenerator(gemini, apiKeys));
  tts = TtsService(cache: db, readApiKey: apiKeys.readKey);
}

Future<void> _show(WidgetTester t, Widget home) async {
  await t.pumpWidget(const SizedBox());
  // A phone falls back to its system fonts for IPA and emoji; the test
  // engine does not, so name the fallback here.
  const fallback = ['SystemText', 'SystemEmoji'];
  final base = AppTheme.build();
  final theme = base.copyWith(
    textTheme: base.textTheme.apply(fontFamilyFallback: fallback),
    appBarTheme: base.appBarTheme.copyWith(
        titleTextStyle: base.appBarTheme.titleTextStyle
            ?.copyWith(fontFamilyFallback: fallback)),
  );
  await t.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp(
        debugShowCheckedModeBanner: false, theme: theme, home: home),
  ));
  await _settle(t);
}

/// Real time for database futures, then frames for the animations.
Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _save(WidgetTester t, String name) => t.runAsync(() async {
      final boundary =
          _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('docs/screenshots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });

void main() {
  testWidgets('make screenshots', (t) async {
    t.view.physicalSize = _size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final story = _story();
    await t.runAsync(() async {
      const f = 'assets/fonts';
      await _loadFont('Inter', [
        for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
          '$f/Inter-$w.ttf',
      ]);
      await _loadFont('Lora', [
        for (final w in ['Regular', 'SemiBold', 'Bold']) '$f/Lora-$w.ttf',
      ]);
      final flutter = Platform.environment['FLUTTER_ROOT'];
      await _loadFont('MaterialIcons', [
        '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
      await _loadFont('SystemText', [r'C:\Windows\Fonts\segoeui.ttf']);
      await _loadFont('SystemEmoji', [r'C:\Windows\Fonts\seguiemj.ttf']);
      await _seed(story);
    });

    shellTab.value = 0;
    await _show(t, const HomeShell());
    await _save(t, 'home');

    await _show(t, ReadingScreen(story: story));
    final tokens = story.paragraphs[0];
    final i = tokens.indexWhere((k) => k.surface == 'searched');
    final (sentence, at) = _sentence(story, i);
    showWordPopup(t.element(find.byType(ReadingScreen)),
        token: tokens[i], sentence: sentence, highlightIndex: at);
    await _settle(t);
    await _save(t, 'word');

    await _show(t, ReadingScreen(story: story));
    final first = Story.joinTokens(tokens.take(3).toList());
    await t.longPress(find.textContaining(first, findRichText: true).first);
    await _settle(t);
    await _save(t, 'sentence');

    await t.pumpWidget(const SizedBox());
    await t.runAsync(db.close);
  });
}

/// The sentence of token [i] in the first paragraph, and its index there.
(List<StoryToken>, int) _sentence(Story story, int i) {
  final r = story.sentenceRanges(0).firstWhere((r) => i >= r.$1 && i <= r.$2);
  return (story.paragraphs[0].sublist(r.$1, r.$2 + 1), i - r.$1);
}
