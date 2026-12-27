import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/audio/english_audio.dart';
import 'package:hikaye_ingilizce/audio/tts_service.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('Commons file URL uses the md5 path', () {
    expect(DictionaryAudio.commonsFileUrl('En-us-hello.ogg').toString(),
        'https://upload.wikimedia.org/wikipedia/commons/5/52/En-us-hello.ogg');
  });

  test('word recording: US first, then UK, none for odd words', () async {
    final asked = <String>[];
    final d = DictionaryAudio(httpClient: MockClient((r) async {
      asked.add(r.url.pathSegments.last);
      return r.url.path.endsWith('En-uk-search.ogg')
          ? http.Response.bytes(List.filled(800, 1), 200)
          : http.Response('', 404);
    }));
    final clip = await d.fetch('Search');
    expect(clip?.mime, 'audio/ogg');
    expect(asked, ['En-us-search.ogg', 'En-uk-search.ogg']);
    expect(await d.fetch("don't"), isNull);
  });

  test('TTS model pick prefers flash-lite tts, never pro', () {
    expect(
        GeminiSpeech.pickTtsModel([
          'gemini-3.5-flash-lite',
          'gemini-2.5-pro-preview-tts',
          'gemini-3.8-flash-tts',
          'gemini-3.8-flash-lite-tts',
        ]),
        'gemini-3.8-flash-lite-tts');
    expect(GeminiSpeech.pickTtsModel(['gemini-2.5-pro-preview-tts']), isNull);
  });

  test('audio is found in both answer shapes, PCM gets a WAV header', () {
    final pcm = base64Encode(List.filled(300, 7));
    final generateContent = {
      'candidates': [
        {
          'content': {
            'parts': [
              {
                'inlineData': {
                  'mimeType': 'audio/L16;codec=pcm;rate=24000',
                  'data': pcm,
                },
              },
            ],
          },
        },
      ],
    };
    final interactions = {
      'steps': [
        {
          'content': [
            {'type': 'audio', 'data': pcm},
          ],
        },
      ],
    };
    final a = GeminiSpeech.findAudio(generateContent)!;
    expect(a.mime, startsWith('audio/L16'));
    expect(GeminiSpeech.findAudio(interactions)?.data, pcm);

    final wav = GeminiSpeech.toPlayable(base64Decode(a.data), a.mime);
    expect(wav.mime, 'audio/wav');
    expect(ascii.decode(wav.bytes.sublist(0, 4)), 'RIFF');
    expect(wav.bytes.length, 44 + 300);
    final rate = ByteData.sublistView(wav.bytes).getUint32(24, Endian.little);
    expect(rate, 24000);
  });

  test('cache keys: words by name, texts by a stable hash', () {
    expect(TtsService.cacheKey(' Searched '), 'word:searched');
    final k = TtsService.cacheKey('The door was open.');
    expect(k, startsWith('speech:'));
    expect(TtsService.cacheKey('The door was open.'), k);
    expect(TtsService.cacheKey('The door was closed.'), isNot(k));
  });

  group('source order and cache', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    TtsService service(MockClient client, {String? key = 'KEY'}) =>
        TtsService(
          cache: db,
          readApiKey: () async => key,
          dictionary: DictionaryAudio(httpClient: client),
          speech: GeminiSpeech(httpClient: client),
        );

    test('word: recording, cached for offline', () async {
      var calls = 0;
      final client = MockClient((r) async {
        calls++;
        return r.url.host == 'upload.wikimedia.org'
            ? http.Response.bytes(List.filled(800, 1), 200)
            : http.Response('', 500);
      });
      final s = service(client);
      expect((await s.englishClip('hello'))?.mime, 'audio/ogg');
      final before = calls;
      expect((await s.englishClip('hello'))?.mime, 'audio/ogg');
      expect(calls, before, reason: 'second time comes from the cache');
    });

    test('sentence: Gemini speech; without a key nothing is downloaded',
        () async {
      final client = MockClient((r) async {
        if (r.url.path.endsWith('/models')) {
          return http.Response(
              jsonEncode({
                'models': [
                  {'name': 'models/gemini-3.8-flash-lite-tts'},
                ],
              }),
              200);
        }
        if (r.url.path.endsWith('/interactions')) {
          final body = jsonDecode(r.body) as Map;
          expect(body['model'], 'gemini-3.8-flash-lite-tts');
          return http.Response(
              jsonEncode({
                'steps': [
                  {
                    'content': [
                      {
                        'type': 'audio',
                        'mime_type': 'audio/wav',
                        'data': base64Encode(GeminiSpeech.wavFromPcm16(
                            Uint8List.fromList(List.filled(400, 3)))),
                      },
                    ],
                  },
                ],
              }),
              200);
        }
        return http.Response('', 404);
      });
      final clip = await service(client).englishClip('The door was open.');
      expect(clip?.mime, 'audio/wav');

      final none = await service(client, key: null)
          .englishClip('Another sentence here.');
      expect(none, isNull, reason: 'falls back to the device voice');
    });
  });
}
