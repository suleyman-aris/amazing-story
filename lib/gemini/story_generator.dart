import 'package:flutter/foundation.dart';

import '../story/story.dart';
import '../story/story_pool.dart';
import 'api_key_store.dart';
import 'gemini_client.dart';
import 'story_prompt.dart';
import 'story_validator.dart';

/// Generates one valid story: prompt → Gemini → validate, up to
/// [maxAttempts] times (PRD §6). Key / quota / network errors stop at once.
class StoryGenerator implements StorySource {
  StoryGenerator(
    this._client,
    this._keys, {
    this.maxAttempts = 3,
    this.busyRetryDelays = const [
      Duration(seconds: 5),
      Duration(seconds: 15),
      Duration(seconds: 30),
    ],
    this.maxModelSwitches = 2,
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final GeminiClient _client;
  final ApiKeyStore _keys;
  final int maxAttempts;

  /// Waits before retrying when Gemini is busy (5xx, e.g. "503 high
  /// demand") and no other model is left to try. These retries do not
  /// count as failed stories.
  final List<Duration> busyRetryDelays;

  /// When a model is busy, first try up to this many other models (no
  /// wait). The switch is for this story only; the saved model stays.
  final int maxModelSwitches;
  final Future<void> Function(Duration) _wait;

  @override
  Future<Story> generate(StoryRequest request) async {
    final key = await _keys.readKey();
    if (key == null) throw GeminiException(GeminiErrorKind.noKey);
    var model = await _keys.readModel() ?? GeminiClient.preferredModels.first;

    final basePrompt = buildStoryPrompt(request);
    var prompt = basePrompt;
    var modelRefreshed = false;
    var busyRetries = 0;
    final tried = <String>{model};
    List<String>? available;
    Object? lastProblem;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      final String raw;
      try {
        raw = await _client.generateJson(
          apiKey: key,
          model: model,
          prompt: prompt,
          schema: storyJsonSchema,
        );
      } on GeminiException catch (e) {
        // Model retired or renamed (404): pick a new one once.
        if (e.kind == GeminiErrorKind.server &&
            e.detail.startsWith('404') &&
            !modelRefreshed) {
          modelRefreshed = true;
          final picked = GeminiClient.pickModel(await _client.listModels(key));
          if (picked != null && picked != model) {
            model = picked;
            tried.add(model);
            await _keys.saveModel(model);
            attempt--; // does not count as a failed story
            continue;
          }
        }
        final busy =
            e.kind == GeminiErrorKind.server && e.detail.startsWith('5');
        // Busy: try another model right away (each is busy separately).
        if (busy && tried.length <= maxModelSwitches) {
          available ??= await _availableModels(key);
          final other = GeminiClient.fallbackModel(available, tried);
          if (other != null) {
            debugPrint('Gemini busy on $model (${e.detail.split('\n').first}), '
                'trying $other');
            model = other;
            tried.add(other);
            attempt--;
            continue;
          }
        }
        // Still busy: wait a bit and try again.
        if (busy && busyRetries < busyRetryDelays.length) {
          final delay = busyRetryDelays[busyRetries++];
          debugPrint('Gemini busy (${e.detail.split('\n').first}), '
              'retrying in ${delay.inSeconds}s');
          await _wait(delay);
          attempt--;
          continue;
        }
        if (e.kind != GeminiErrorKind.invalidOutput) rethrow;
        lastProblem = e;
        continue;
      }
      try {
        final story = validateStory(raw, request);
        debugPrint('Story generated ($model, attempt $attempt): '
            '${story.wordCount} words, '
            '${(tappableShare(story) * 100).round()}% with meanings');
        return story;
      } on StoryValidationException catch (e) {
        debugPrint('Story rejected ($model, attempt $attempt): $e');
        lastProblem = e;
        prompt = '$basePrompt\n'
            'IMPORTANT: your previous answer was rejected because: '
            '${e.problems.join('; ')}. Fix this.';
      }
    }
    throw GeminiException(GeminiErrorKind.invalidOutput, '$lastProblem');
  }

  /// Models the key can use; empty if the list cannot be fetched.
  Future<List<String>> _availableModels(String key) async {
    try {
      return await _client.listModels(key);
    } on GeminiException catch (e) {
      debugPrint('Could not list models: $e');
      return const [];
    }
  }
}
