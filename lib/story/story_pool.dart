import 'dart:math';

import 'package:flutter/foundation.dart';

import '../gemini/gemini_client.dart';
import '../gemini/story_ideas.dart';
import '../gemini/story_prompt.dart';
import '../level/cefr_level.dart';
import '../level/level_repository.dart';
import 'story.dart';
import 'story_repository.dart';

/// Something that turns a request into a story (Gemini in the app,
/// a fake in tests).
abstract interface class StorySource {
  Future<Story> generate(StoryRequest request);
}

/// Keeps [target] stories ready (PRD §6) and exposes
/// the "Hikaye üretiliyor…" / error state to the UI (PRD §9).
class StoryPool extends ChangeNotifier {
  StoryPool({
    required this._repo,
    required this._levels,
    required this._source,
    this.target = 2,
    Random? random,
  }) : _random = random ?? Random();

  final StoryRepository _repo;
  final LevelRepository _levels;
  final StorySource _source;
  final Random _random;
  final int target;

  static const genres = ['daily', 'adventure', 'mystery'];

  bool _generating = false;
  bool get generating => _generating;

  GeminiErrorKind? _lastError;
  String _lastErrorDetail = '';

  /// Why the last generation failed; null after a success.
  GeminiErrorKind? get lastError => _lastError;

  /// Technical detail of the last failure (HTTP status, validator problem),
  /// shown small under the message so a failure on a phone can be reported.
  String get lastErrorDetail => _lastErrorDetail;

  /// Bumped every time a story is added, so screens can reload.
  int _added = 0;
  int get added => _added;

  /// Fills the pool up to [target] ready stories, one at a time.
  /// Default target 2: a new story is written only when fewer than 2 unread
  /// stories are left (user's choice, Dec 2026: saves the daily quota).
  Future<void> fill() => _run(() async {
        while (await _repo.countReady() < target) {
          await _generateOne();
        }
      });

  /// "Yeni hikaye üret": one more story, even if the pool is full.
  Future<void> generateOne() => _run(_generateOne);

  /// Hides an error message (e.g. after the user fixed the key).
  void clearError() {
    _lastError = null;
    _lastErrorDetail = '';
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_generating) return;
    _generating = true;
    _lastError = null;
    _lastErrorDetail = '';
    notifyListeners();
    try {
      await work();
    } on GeminiException catch (e) {
      _lastError = e.kind;
      _lastErrorDetail = e.detail;
      debugPrint('Story generation failed: $e');
    } catch (e) {
      _lastError = GeminiErrorKind.server;
      _lastErrorDetail = '$e';
      debugPrint('Story generation failed: $e');
    } finally {
      _generating = false;
      notifyListeners();
    }
  }

  Future<void> _generateOne() async {
    final level = await _levels.current() ?? CefrLevel.a2;
    final plan = await _repo.planNextStory();
    final last = await _repo.latestGenre();
    final options = genres.where((g) => g != last).toList();
    final genre = options[_random.nextInt(options.length)];
    final story = await _source.generate(StoryRequest(
      level: level,
      genre: genre,
      idea: randomStoryIdea(genre, _random),
      avoidTitles: await _repo.recentTitles(),
      review: plan.review,
      reinforce: plan.reinforce,
      newWordCount: plan.newWordCount,
      avoidAsNew: await _repo.trackedLemmas(),
    ));
    await _repo.addStory(story);
    _added++;
    notifyListeners();
  }
}
