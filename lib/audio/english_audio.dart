import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// A piece of downloaded audio, ready to play or to cache.
class AudioClip {
  AudioClip(this.bytes, this.mime);

  final Uint8List bytes;
  final String mime;
}

/// Real recordings of single English words by native speakers, from
/// Wikimedia Commons (the files Wiktionary uses, e.g. "En-us-hello.ogg"):
/// free, no key. Not every word has one; then the caller falls back.
class DictionaryAudio {
  DictionaryAudio({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final http.Client _http;
  static const _timeout = Duration(seconds: 10);

  /// American recording first, then British.
  static const _prefixes = ['En-us-', 'En-uk-'];

  /// Direct file URL on upload.wikimedia.org (it allows browser
  /// requests, unlike the redirecting Special:FilePath page).
  /// Path = first hex digit / first two hex digits of md5(file name).
  static Uri commonsFileUrl(String fileName) {
    final name = fileName.replaceAll(' ', '_');
    final hash = md5.convert(utf8.encode(name)).toString();
    return Uri.https('upload.wikimedia.org',
        '/wikipedia/commons/${hash[0]}/${hash.substring(0, 2)}/$name');
  }

  /// Null when there is no recording or the service cannot be reached.
  Future<AudioClip?> fetch(String word) async {
    final w = word.trim().toLowerCase();
    if (!RegExp(r'^[a-z][a-z-]*$').hasMatch(w)) return null;
    for (final prefix in _prefixes) {
      try {
        final res =
            await _http.get(commonsFileUrl('$prefix$w.ogg')).timeout(_timeout);
        if (res.statusCode == 200 && res.bodyBytes.length > 500) {
          return AudioClip(res.bodyBytes, 'audio/ogg');
        }
        if (res.statusCode != 404) {
          debugPrint('Word recording "$w": HTTP ${res.statusCode}');
          return null; // rate limit or outage: do not try more names
        }
      } catch (e) {
        debugPrint('Word recording "$w" failed: $e');
        return null;
      }
    }
    return null;
  }
}

/// Spoken English from Gemini's speech (TTS) models, with the user's own
/// Gemini key. Free tier exists for the Flash TTS models (Dec 2026 docs).
class GeminiSpeech {
  GeminiSpeech({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final http.Client _http;
  static const _base = 'https://generativelanguage.googleapis.com/v1beta';
  static const _timeout = Duration(seconds: 90);

  /// Used when the models list cannot be read.
  static const defaultModel = 'gemini-3.8-flash-lite-tts';

  /// A clear voice; the style text asks for American English.
  static const voice = 'Kore';
  static const style =
      'Read in clear, natural American English at a calm pace, '
      'for a learner of English';

  String? _model;

  /// Picks a TTS model the key can use: Flash-Lite TTS first (cheapest),
  /// then Flash TTS; "pro" TTS has no free tier.
  static String? pickTtsModel(List<String> models) {
    final tts = models
        .where((m) => m.contains('tts') && !m.contains('pro'))
        .toList();
    for (final kind in ['flash-lite-tts', 'flash-tts']) {
      final stable = tts.where((m) => m.contains(kind) && !m.contains('preview'));
      if (stable.isNotEmpty) return stable.first;
      final any = tts.where((m) => m.contains(kind));
      if (any.isNotEmpty) return any.first;
    }
    return tts.isEmpty ? null : tts.first;
  }

  Future<String> _modelFor(String key) async {
    final cached = _model;
    if (cached != null) return cached;
    try {
      final res = await _http.get(Uri.parse('$_base/models?pageSize=1000'),
          headers: {'x-goog-api-key': key}).timeout(_timeout);
      if (res.statusCode == 200) {
        final models = [
          for (final m in ((jsonDecode(res.body) as Map)['models'] as List? ??
              const []))
            ((m as Map)['name'] as String).replaceFirst('models/', ''),
        ];
        return _model = pickTtsModel(models) ?? defaultModel;
      }
    } catch (_) {}
    return defaultModel;
  }

  /// Null on any failure (no internet, quota, model not available).
  Future<AudioClip?> synthesize(String text, {required String key}) async {
    final model = await _modelFor(key);
    final headers = {
      'x-goog-api-key': key,
      'Content-Type': 'application/json',
    };
    try {
      // Current docs: Interactions API, returns a WAV file.
      var res = await _http
          .post(
            Uri.parse('$_base/interactions'),
            headers: headers,
            body: jsonEncode({
              'model': model,
              'input': [
                {
                  'type': 'user_input',
                  'content': [
                    {
                      'type': 'text',
                      'text': text,
                      'annotations': [
                        {'type': 'speech_metadata', 'style': style},
                      ],
                    },
                  ],
                },
              ],
              'response_format': {'type': 'audio'},
              'generation_config': {
                'speech_config': [
                  {'voice': voice},
                ],
              },
            }),
          )
          .timeout(_timeout);
      // Older form, still served by some models: generateContent.
      if (res.statusCode == 400 || res.statusCode == 404) {
        res = await _http
            .post(
              Uri.parse('$_base/models/$model:generateContent'),
              headers: headers,
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {'text': '$style:\n$text'},
                    ],
                  },
                ],
                'generationConfig': {
                  'responseModalities': ['AUDIO'],
                  'speechConfig': {
                    'voiceConfig': {
                      'prebuiltVoiceConfig': {'voiceName': voice},
                    },
                  },
                },
              }),
            )
            .timeout(_timeout);
      }
      if (res.statusCode != 200) {
        debugPrint('Gemini speech failed: ${res.statusCode} '
            '${res.body.length > 200 ? res.body.substring(0, 200) : res.body}');
        return null;
      }
      final found = findAudio(jsonDecode(res.body));
      if (found == null) {
        debugPrint('Gemini speech: no audio in the answer');
        return null;
      }
      return toPlayable(base64Decode(found.data), found.mime);
    } catch (e) {
      debugPrint('Gemini speech failed: $e');
      return null;
    }
  }

  /// Finds base64 audio anywhere in the answer: `inlineData` /
  /// `inline_data` parts (generateContent) or `data` next to an audio
  /// type or mime type (Interactions). Picks the longest one.
  static ({String data, String mime})? findAudio(Object? json) {
    ({String data, String mime})? best;
    void visit(Object? node) {
      if (node is Map) {
        final data = node['data'];
        final mime = (node['mimeType'] ?? node['mime_type'] ?? '').toString();
        final type = (node['type'] ?? '').toString();
        if (data is String &&
            data.length > 100 &&
            (mime.startsWith('audio') || type.contains('audio'))) {
          if (best == null || data.length > best!.data.length) {
            best = (data: data, mime: mime.isEmpty ? 'audio/wav' : mime);
          }
        }
        node.values.forEach(visit);
      } else if (node is List) {
        node.forEach(visit);
      }
    }

    visit(json);
    return best;
  }

  /// WAV and MP3 play as they are; raw 16-bit PCM ("audio/L16") gets a
  /// WAV header so every player can read it.
  static AudioClip toPlayable(Uint8List bytes, String mime) {
    final isRiff = bytes.length > 4 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46;
    if (isRiff) return AudioClip(bytes, 'audio/wav');
    final m = mime.toLowerCase();
    if (m.contains('mpeg') || m.contains('mp3')) return AudioClip(bytes, m);
    final rate =
        int.tryParse(RegExp(r'rate=(\d+)').firstMatch(m)?.group(1) ?? '') ??
            24000;
    return AudioClip(wavFromPcm16(bytes, sampleRate: rate), 'audio/wav');
  }

  static Uint8List wavFromPcm16(Uint8List pcm,
      {int sampleRate = 24000, int channels = 1}) {
    final header = ByteData(44);
    void ascii(int at, String s) {
      for (var i = 0; i < s.length; i++) {
        header.setUint8(at + i, s.codeUnitAt(i));
      }
    }

    ascii(0, 'RIFF');
    header.setUint32(4, 36 + pcm.length, Endian.little);
    ascii(8, 'WAVE');
    ascii(12, 'fmt ');
    header.setUint32(16, 16, Endian.little); // fmt chunk size
    header.setUint16(20, 1, Endian.little); // PCM
    header.setUint16(22, channels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * channels * 2, Endian.little);
    header.setUint16(32, channels * 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    ascii(36, 'data');
    header.setUint32(40, pcm.length, Endian.little);
    return Uint8List.fromList([...header.buffer.asUint8List(), ...pcm]);
  }
}
