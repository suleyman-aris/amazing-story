import 'dart:math';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/gemini/api_key_store.dart';
import 'package:hikaye_ingilizce/gemini/gemini_client.dart';
import 'package:hikaye_ingilizce/gemini/story_generator.dart';
import 'package:hikaye_ingilizce/gemini/story_ideas.dart';
import 'package:hikaye_ingilizce/gemini/story_prompt.dart';
import 'package:hikaye_ingilizce/gemini/story_validator.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/story/story.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response ok(String text) => http.Response.bytes(
      utf8.encode(jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': text},
              ],
            },
          },
        ],
      })),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

http.Response err(int code, String status, String message) => http.Response(
      jsonEncode({
        'error': {'code': code, 'status': status, 'message': message},
      }),
      code,
    );

/// A valid generated story containing "search" (reinforce) and "strange"
/// (review): the bundled sample, which already has both.
String sampleJson() =>
    File('assets/stories/sample_story.json').readAsStringSync();

StoryRequest request({List<String> review = const [], List<String> reinforce = const []}) =>
    StoryRequest(
      level: CefrLevel.a2plus,
      genre: 'mystery',
      review: review,
      reinforce: reinforce,
      avoidAsNew: {'shiny'},
      targetWords: 150,
    );

void main() {
  group('GeminiClient', () {
    test('sends key in header, schema in config, returns the text', () async {
      late http.Request sent;
      final client = GeminiClient(
        httpClient: MockClient((r) async {
          sent = r;
          return ok('{"a":1}');
        }),
      );
      final text = await client.generateJson(
          apiKey: 'KEY', model: 'm1', prompt: 'hi', schema: {'type': 'object'});
      expect(text, '{"a":1}');
      expect(sent.url.path, endsWith('/models/m1:generateContent'));
      expect(sent.headers['x-goog-api-key'], 'KEY');
      expect(sent.url.query, isNot(contains('KEY')), reason: 'key not in URL');
      final config = (jsonDecode(sent.body) as Map)['generationConfig'] as Map;
      expect(config['responseMimeType'], 'application/json');
      expect(config['responseJsonSchema'], {'type': 'object'});
    });

    test('maps errors to kinds', () async {
      Future<GeminiErrorKind> kindFor(http.Response res) async {
        final c = GeminiClient(httpClient: MockClient((_) async => res));
        try {
          await c.generateJson(apiKey: 'k', model: 'm', prompt: 'p');
          fail('should throw');
        } on GeminiException catch (e) {
          return e.kind;
        }
      }

      expect(await kindFor(err(400, 'INVALID_ARGUMENT', 'API key not valid. API_KEY_INVALID')),
          GeminiErrorKind.invalidKey);
      expect(await kindFor(err(403, 'PERMISSION_DENIED', 'denied')),
          GeminiErrorKind.invalidKey);
      expect(await kindFor(err(429, 'RESOURCE_EXHAUSTED', 'quota')),
          GeminiErrorKind.quota);
      expect(await kindFor(err(500, 'INTERNAL', 'oops')), GeminiErrorKind.server);
    });

    test('network failure is reported as network', () async {
      final c = GeminiClient(
          httpClient: MockClient((_) async => throw http.ClientException('offline')));
      expect(
        () => c.generateJson(apiKey: 'k', model: 'm', prompt: 'p'),
        throwsA(isA<GeminiException>()
            .having((e) => e.kind, 'kind', GeminiErrorKind.network)),
      );
    });

    test('if the schema is rejected, retries once without it', () async {
      var calls = 0;
      final c = GeminiClient(
        httpClient: MockClient((r) async {
          calls++;
          final config = (jsonDecode(r.body) as Map)['generationConfig'] as Map;
          return config.containsKey('responseJsonSchema')
              ? err(400, 'INVALID_ARGUMENT', 'Unknown name "responseJsonSchema"')
              : ok('{}');
        }),
      );
      expect(
          await c.generateJson(
              apiKey: 'k', model: 'm', prompt: 'p', schema: {'type': 'object'}),
          '{}');
      expect(calls, 2);
    });

    test('listModels + pickModel prefer a stable flash-lite model', () async {
      final c = GeminiClient(
        httpClient: MockClient((_) async => http.Response(
              jsonEncode({
                'models': [
                  {'name': 'models/gemini-embedding-2', 'supportedGenerationMethods': ['embedContent']},
                  {'name': 'models/gemini-9-flash-preview', 'supportedGenerationMethods': ['generateContent']},
                  {'name': 'models/gemini-9-flash-lite', 'supportedGenerationMethods': ['generateContent']},
                ],
              }),
              200,
            )),
      );
      final models = await c.listModels('k');
      expect(models, ['gemini-9-flash-preview', 'gemini-9-flash-lite']);
      expect(GeminiClient.pickModel(models), 'gemini-9-flash-lite');
      expect(GeminiClient.pickModel(['x', 'gemini-3.5-flash-lite']),
          'gemini-3.5-flash-lite');
    });
  });

  group('validateStory', () {
    test('accepts a good story and sets roles from our plan', () {
      final s = validateStory(
          sampleJson(), request(review: ['search'], reinforce: ['strange']));
      expect(s.level, 'A2+');
      expect(s.genre, 'mystery');
      final roles = {
        for (final t in s.allTokens.where((t) => t.isTarget)) t.lemma: t.role,
      };
      expect(roles['search'], 'review');
      expect(roles['strange'], 'reinforce');
      expect(roles.containsKey('shiny'), isFalse,
          reason: '"shiny" is already tracked, so it is not new');
      expect(roles['worried'], 'new');
    });

    test('rejects a story missing a required word', () {
      expect(
        () => validateStory(sampleJson(), request(reinforce: ['elephant'])),
        throwsA(isA<StoryValidationException>().having(
            (e) => e.problems.join(), 'problems', contains('elephant'))),
      );
    });

    test('rejects non-JSON and too short stories', () {
      expect(() => validateStory('Once upon a time', request()),
          throwsA(isA<StoryValidationException>()));
      expect(
          () => validateStory(
              '{"title":"x","paragraphs":[[{"surface":"Hi"}]]}', request()),
          throwsA(isA<StoryValidationException>()));
    });

    test('fixes glued punctuation, quotes, fences and missing meanings', () {
      final words = List.filled(
              80, '{"surface":"word","lemma":"word","tr_in_context":"kelime"}')
          .join(',');
      final raw = '```json\n{"title":"T","paragraphs":[['
          '{"surface":"\\"Hello,","lemma":"Hello","tr_in_context":"merhaba","ipa":"/həˈloʊ/"},'
          '{"surface":"he"},{"surface":"said","lemma":"say"},'
          '{"surface":"\\""},'
          '$words]]}\n```';
      final s = validateStory(raw, request());
      final t = s.paragraphs.first;
      expect(t.take(3).map((x) => x.surface), ['“', 'Hello', ',']);
      expect(t[1].lemma, 'hello');
      expect(t[1].trLemma, 'merhaba', reason: 'copied from tr_in_context');
      expect(t[1].ipa, 'həˈloʊ');
      expect(t[4].isTappable, isFalse, reason: 'no Turkish meaning given');
      expect(t[5].surface, '”');
      expect(Story.joinTokens(t.take(6).toList()), '“Hello, he said”');
    });
  });

  test('rejects a story whose words have no meanings', () {
    // The same sample, but the model left out every meaning.
    final j = jsonDecode(sampleJson()) as Map<String, dynamic>;
    for (final p in j['paragraphs'] as List) {
      for (final t in p as List) {
        (t as Map).remove('tr_in_context');
        t.remove('tr_lemma');
      }
    }
    expect(
      () => validateStory(jsonEncode(j), request()),
      throwsA(isA<StoryValidationException>().having(
          (e) => e.problems.join(), 'problems', contains('meaning'))),
    );
    expect(tappableShare(validateStory(sampleJson(), request())),
        greaterThan(minTappableShare));
  });

  test('a required word without a meaning counts as missing', () {
    final j = jsonDecode(sampleJson()) as Map<String, dynamic>;
    for (final p in j['paragraphs'] as List) {
      for (final t in p as List) {
        if ((t as Map)['lemma'] == 'search') {
          t.remove('tr_in_context');
          t.remove('tr_lemma');
        }
      }
    }
    expect(
      () => validateStory(jsonEncode(j), request(reinforce: ['search'])),
      throwsA(isA<StoryValidationException>().having(
          (e) => e.problems.join(), 'problems', contains('search'))),
    );
  });

  test('schema requires every token key', () {
    final token = ((storyJsonSchema['properties'] as Map)['paragraphs']
        as Map)['items']['items'] as Map;
    expect(token['required'], containsAll(['lemma', 'tr_in_context']));
  });

  group('StoryGenerator', () {
    late AppDatabase db;
    late ApiKeyStore keys;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      keys = ApiKeyStore(db);
    });
    tearDown(() => db.close());

    test('without a key it fails with noKey', () async {
      final g = StoryGenerator(
          GeminiClient(httpClient: MockClient((_) async => ok(sampleJson()))), keys);
      expect(
        () => g.generate(request()),
        throwsA(isA<GeminiException>()
            .having((e) => e.kind, 'kind', GeminiErrorKind.noKey)),
      );
    });

    test('retries a bad answer and tells the model what was wrong', () async {
      await keys.saveKey('KEY');
      final prompts = <String>[];
      final client = GeminiClient(httpClient: MockClient((r) async {
        final body = jsonDecode(r.body) as Map;
        prompts.add(body['contents'][0]['parts'][0]['text'] as String);
        return prompts.length == 1 ? ok('not json') : ok(sampleJson());
      }));
      final story = await StoryGenerator(client, keys)
          .generate(request(reinforce: ['search']));
      expect(story.title, 'The Missing Key');
      expect(prompts.length, 2);
      expect(prompts[1], contains('previous answer was rejected'));
    });

    test('gives up after 3 bad answers', () async {
      await keys.saveKey('KEY');
      var calls = 0;
      final client = GeminiClient(httpClient: MockClient((_) async {
        calls++;
        return ok('{"title":"x","paragraphs":[]}');
      }));
      await expectLater(
        StoryGenerator(client, keys).generate(request()),
        throwsA(isA<GeminiException>()
            .having((e) => e.kind, 'kind', GeminiErrorKind.invalidOutput)),
      );
      expect(calls, 3);
    });

    test('busy (503) is retried after a wait, then gives up', () async {
      await keys.saveKey('KEY');
      var calls = 0;
      final waits = <Duration>[];
      // No other model available, so busy errors are waited out.
      Future<http.Response> models() async => http.Response('{}', 200);
      final client = GeminiClient(httpClient: MockClient((r) async {
        if (r.method == 'GET') return models();
        calls++;
        return calls < 3
            ? err(503, 'UNAVAILABLE', 'high demand')
            : ok(sampleJson());
      }));
      final story = await StoryGenerator(client, keys, wait: (d) async {
        waits.add(d);
      }).generate(request());
      expect(story.title, 'The Missing Key');
      expect(waits, hasLength(2));

      calls = 0;
      waits.clear();
      final alwaysBusy = GeminiClient(httpClient: MockClient((r) async {
        if (r.method == 'GET') return models();
        calls++;
        return err(503, 'UNAVAILABLE', 'high demand');
      }));
      await expectLater(
        StoryGenerator(alwaysBusy, keys, wait: (d) async => waits.add(d))
            .generate(request()),
        throwsA(isA<GeminiException>()
            .having((e) => e.kind, 'kind', GeminiErrorKind.server)
            .having((e) => e.detail, 'detail', startsWith('503'))),
      );
      expect(calls, 4, reason: '1 try + 3 busy retries');
    });

    test('busy model: switches to another model without waiting', () async {
      await keys.saveKey('KEY');
      final used = <String>[];
      final waits = <Duration>[];
      final client = GeminiClient(httpClient: MockClient((r) async {
        if (r.method == 'GET') {
          return http.Response(jsonEncode({
            'models': [
              for (final m in [
                'gemini-3.5-flash-lite',
                'gemini-3.1-flash-lite',
                'gemini-3.8-flash-lite-tts',
              ])
                {
                  'name': 'models/$m',
                  'supportedGenerationMethods': ['generateContent'],
                },
            ],
          }), 200);
        }
        final model = RegExp(r'models/([^:]+):').firstMatch(r.url.path)![1]!;
        used.add(model);
        return model == 'gemini-3.5-flash-lite'
            ? err(503, 'UNAVAILABLE', 'high demand')
            : ok(sampleJson());
      }));
      final story = await StoryGenerator(client, keys,
          wait: (d) async => waits.add(d)).generate(request());
      expect(story.title, 'The Missing Key');
      expect(used, ['gemini-3.5-flash-lite', 'gemini-3.1-flash-lite']);
      expect(waits, isEmpty);
      expect(await keys.readModel(), isNull,
          reason: 'the switch is for this story only');
    });

    test('fallbackModel skips tried, speech and preview models', () {
      expect(
        GeminiClient.fallbackModel(
          ['gemini-3.5-flash-lite', 'gemini-3.8-flash-tts', 'gemini-4-flash-preview', 'gemini-4-flash'],
          {'gemini-3.5-flash-lite'},
        ),
        'gemini-4-flash',
      );
      expect(GeminiClient.fallbackModel(['gemini-3.5-flash-lite'], {'gemini-3.5-flash-lite'}), isNull);
    });

    test('quota errors are not retried', () async {
      await keys.saveKey('KEY');
      var calls = 0;
      final client = GeminiClient(httpClient: MockClient((_) async {
        calls++;
        return err(429, 'RESOURCE_EXHAUSTED', 'quota');
      }));
      await expectLater(
        StoryGenerator(client, keys).generate(request()),
        throwsA(isA<GeminiException>()
            .having((e) => e.kind, 'kind', GeminiErrorKind.quota)),
      );
      expect(calls, 1);
    });

    test('a retired model (404) is replaced from the models list', () async {
      await keys.saveKey('KEY');
      await keys.saveModel('gemini-old');
      final client = GeminiClient(httpClient: MockClient((r) async {
        if (r.method == 'GET') {
          return http.Response(
              jsonEncode({
                'models': [
                  {'name': 'models/gemini-new-flash-lite', 'supportedGenerationMethods': ['generateContent']},
                ],
              }),
              200);
        }
        return r.url.path.contains('gemini-old')
            ? err(404, 'NOT_FOUND', 'model not found')
            : ok(sampleJson());
      }));
      final story = await StoryGenerator(client, keys).generate(request());
      expect(story.title, 'The Missing Key');
      expect(await keys.readModel(), 'gemini-new-flash-lite');
    });
  });

  group('story variety', () {
    test('prompt carries the idea and the titles to avoid', () {
      final p = buildStoryPrompt(StoryRequest(
        level: CefrLevel.a2plus,
        genre: 'mystery',
        review: const [],
        reinforce: const ['key'],
        idea: randomStoryIdea('mystery', Random(3)),
        avoidTitles: const ['The Missing Key'],
      ));
      expect(p, contains('Build the story on this idea: Setting:'));
      expect(p, contains('"The Missing Key"'));
      expect(p, contains('do not build the plot or the title around them'));
    });

    test('a repeated title is rejected', () {
      final r = StoryRequest(
        level: CefrLevel.a2plus,
        genre: 'mystery',
        review: const [],
        reinforce: const [],
        avoidTitles: const ['the missing key!'],
      );
      expect(
        () => validateStory(sampleJson(), r),
        throwsA(isA<StoryValidationException>().having(
            (e) => e.problems.join(), 'problems', contains('already used'))),
      );
    });
  });
}
