import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/database.dart';
import 'english_audio.dart';

/// The single speech entry point (PRD §11: story audio, popup word and
/// root word all call [speak]).
///
/// English audio comes, in order, from:
/// 1. the local cache (plays offline),
/// 2. single words: a real recording from the Free Dictionary API,
/// 3. Gemini speech (the user's Gemini key, free tier),
/// 4. the device's own voice, as the last resort.
/// Downloaded audio is cached, so each word / story is fetched once.
class TtsService {
  TtsService({
    this.speed = 1.0,
    AppDatabase? cache,
    Future<String?> Function()? readApiKey,
    DictionaryAudio? dictionary,
    GeminiSpeech? speech,
  })  : _cache = cache, // ignore: prefer_initializing_formals
        _readApiKey = readApiKey, // ignore: prefer_initializing_formals
        _dictionary = dictionary ?? DictionaryAudio(),
        _speech = speech ?? GeminiSpeech();

  final AppDatabase? _cache;
  final Future<String?> Function()? _readApiKey;
  final DictionaryAudio _dictionary;
  final GeminiSpeech _speech;

  FlutterTts? _tts;
  AudioPlayer? _player;
  StreamSubscription<void>? _playerDone;

  /// After a Gemini speech failure (quota, no internet), skip it for a
  /// while instead of waiting on it for every tap.
  DateTime? _speechPausedUntil;

  /// User speed from Settings (e.g. 0.8x). 1.0 = normal.
  double speed;

  /// Id of what is being spoken right now, or null when silent.
  /// Lets every speaker button show its own playing state.
  final ValueNotifier<String?> speaking = ValueNotifier(null);

  /// Id whose audio is being downloaded (speaker shows a spinner).
  final ValueNotifier<String?> loading = ValueNotifier(null);

  /// Single words go to the dictionary first ("searched", "don't").
  static bool isSingleWord(String text) =>
      RegExp(r"^[A-Za-z][A-Za-z'’-]*$").hasMatch(text.trim());

  /// Cache key; long texts are hashed (FNV-1a, stable on every platform).
  static String cacheKey(String text) {
    final t = text.trim();
    if (isSingleWord(t)) return 'word:${t.toLowerCase()}';
    var h = 0x811c9dc5;
    for (final c in t.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return 'speech:${h.toRadixString(16)}:${t.length}';
  }

  @visibleForTesting
  Future<AudioClip?> englishClip(String text) async {
    final cache = _cache;
    final key = cacheKey(text);
    if (cache != null) {
      final row = await (cache.select(cache.audioClips)
            ..where((c) => c.key.equals(key)))
          .getSingleOrNull();
      if (row != null) return AudioClip(row.bytes, row.mime);
    }

    AudioClip? clip;
    if (isSingleWord(text)) clip = await _dictionary.fetch(text);
    clip ??= await _geminiSpeech(text);

    if (clip != null && cache != null) {
      await cache.into(cache.audioClips).insertOnConflictUpdate(
            AudioClipsCompanion.insert(
              key: key,
              bytes: clip.bytes,
              mime: clip.mime,
              createdAt: Value(DateTime.now()),
            ),
          );
    }
    return clip;
  }

  Future<AudioClip?> _geminiSpeech(String text) async {
    final until = _speechPausedUntil;
    if (until != null && DateTime.now().isBefore(until)) return null;
    final key = await _readApiKey?.call();
    if (key == null) return null;
    final clip = await _speech.synthesize(text, key: key);
    if (clip == null) {
      _speechPausedUntil = DateTime.now().add(const Duration(minutes: 10));
    }
    return clip;
  }

  Future<bool> _playClip(AudioClip clip, String key) async {
    try {
      final player = _player ??= AudioPlayer();
      _playerDone ??= player.onPlayerComplete.listen((_) {
        speaking.value = null;
      });
      await player.stop();
      await player.play(BytesSource(clip.bytes, mimeType: clip.mime));
      await player.setPlaybackRate(speed);
      return true;
    } catch (e) {
      debugPrint('Playing audio failed: $e');
      return false;
    }
  }

  Future<FlutterTts> _engine() async {
    final existing = _tts;
    if (existing != null) return existing;
    final tts = FlutterTts();
    await tts.setLanguage('en-US');
    await _pickEnglishVoice(tts);
    await tts.awaitSpeakCompletion(false);
    void done() => speaking.value = null;
    tts
      ..setCompletionHandler(done)
      ..setCancelHandler(done)
      ..setErrorHandler((_) => done());
    return _tts = tts;
  }

  bool _voiceSet = false;

  /// Device voice fallback: setting only the language is not enough on
  /// a Turkish system, so pick an English voice explicitly.
  /// Voices can load late (Chrome), so this is retried on each speak.
  Future<void> _pickEnglishVoice(FlutterTts tts) async {
    if (_voiceSet) return;
    try {
      final raw = await tts.getVoices;
      if (raw is! List) return;
      final voices = [
        for (final v in raw)
          if (v is Map)
            (
              name: '${v['name'] ?? ''}',
              locale: '${v['locale'] ?? ''}'.replaceAll('_', '-'),
            ),
      ];
      final voice = pickEnglishVoice(voices);
      if (voice == null) return;
      await tts.setVoice({'name': voice.name, 'locale': voice.locale});
      _voiceSet = true;
    } catch (_) {
      // Keep the engine default; better some voice than none.
    }
  }

  /// flutter_tts on Android: 0.5 is roughly normal speed.
  double get _rate => (0.5 * speed).clamp(0.1, 1.0);

  /// Speaks [text]. If [id] is already speaking, stops instead (toggle).
  Future<void> speak(String text, {String? id}) async {
    final key = id ?? text;
    if (speaking.value == key || loading.value == key) {
      await stop();
      return;
    }
    await stop();
    speaking.value = key;
    loading.value = key;
    final clip = await englishClip(text);
    if (loading.value == key) loading.value = null;
    if (speaking.value != key) return; // stopped or replaced meanwhile

    if (clip != null && await _playClip(clip, key)) return;

    final tts = await _engine();
    await _pickEnglishVoice(tts);
    await tts.setSpeechRate(_rate);
    if (speaking.value != key) return;
    await tts.speak(text);
  }

  Future<void> stop() async {
    speaking.value = null;
    loading.value = null;
    await _player?.stop();
    await _tts?.stop();
  }
}

typedef TtsVoice = ({String name, String locale});

/// Best English voice: en-US first, then other English; among those,
/// natural/online voices first (Chrome "Google US English", Edge
/// "... Online (Natural)"). Null if the device has no English voice.
TtsVoice? pickEnglishVoice(List<TtsVoice> voices) {
  int score(TtsVoice v) {
    final locale = v.locale.toLowerCase();
    final name = v.name.toLowerCase();
    if (!locale.startsWith('en')) return -1;
    var s = locale == 'en-us' ? 100 : 50;
    if (name.contains('natural') || name.contains('google')) s += 10;
    // Android: prefer offline voices (PRD: reading works offline).
    if (name.contains('local')) s += 5;
    if (name.contains('network')) s -= 5;
    return s;
  }

  TtsVoice? best;
  var bestScore = -1;
  for (final v in voices) {
    final s = score(v);
    if (s > bestScore) {
      best = v;
      bestScore = s;
    }
  }
  return best;
}
