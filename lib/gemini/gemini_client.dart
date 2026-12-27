import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Why a Gemini call failed; each maps to a message in PRD §9.
enum GeminiErrorKind {
  /// No key saved in Settings.
  noKey,

  /// Key rejected by Google.
  invalidKey,

  /// Daily / per-minute free-tier limit reached (HTTP 429).
  quota,

  /// No internet or the request timed out.
  network,

  /// Google-side error (5xx) or an unexpected response.
  server,

  /// The model answered, but not with a usable story (after retries).
  invalidOutput,
}

class GeminiException implements Exception {
  GeminiException(this.kind, [this.detail = '']);

  final GeminiErrorKind kind;
  final String detail;

  @override
  String toString() => 'GeminiException($kind${detail.isEmpty ? '' : ': $detail'})';
}

/// Minimal REST client for the Gemini API (generateContent + models list).
///
/// Model ids change often (PRD §13), so the model is not hard-coded:
/// [pickModel] chooses one from what the user's key can access.
class GeminiClient {
  GeminiClient({http.Client? httpClient, this.timeout = const Duration(seconds: 90)})
      : _http = httpClient ?? http.Client();

  final http.Client _http;
  final Duration timeout;

  static const _base = 'https://generativelanguage.googleapis.com/v1beta';

  /// Preferred models, first available wins. Fast + cheap "Flash-Lite"
  /// first, as recommended by the docs in Dec 2026.
  static const preferredModels = [
    'gemini-3.5-flash-lite',
    'gemini-3.1-flash-lite',
    'gemini-3.8-flash',
    'gemini-3.6-flash',
    'gemini-2.5-flash-lite',
  ];

  Map<String, String> _headers(String apiKey) => {
        'x-goog-api-key': apiKey,
        'Content-Type': 'application/json',
      };

  /// Model ids the key can use with generateContent. Also checks the key.
  Future<List<String>> listModels(String apiKey) async {
    final res = await _send(() => _http.get(
          Uri.parse('$_base/models?pageSize=1000'),
          headers: _headers(apiKey),
        ));
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return [
      for (final m in (body['models'] as List? ?? const []))
        if (((m as Map)['supportedGenerationMethods'] as List?)
                ?.contains('generateContent') ??
            false)
          (m['name'] as String).replaceFirst('models/', ''),
    ];
  }

  /// Picks the best model from [available] (see [preferredModels]),
  /// else any non-preview "flash" model, else the first one.
  static String? pickModel(List<String> available) {
    for (final p in preferredModels) {
      if (available.contains(p)) return p;
    }
    // Speech (TTS) and other audio/image models cannot write stories.
    for (final kind in ['flash-lite', 'flash']) {
      final match =
          available.where((m) => m.contains(kind) && _isStoryModel(m));
      if (match.isNotEmpty) return match.first;
    }
    return available.isEmpty ? null : available.first;
  }

  /// Another story model to try when the current one is busy: the next
  /// [preferredModels] entry the key can use, else another stable flash
  /// model. Never one from [tried].
  static String? fallbackModel(List<String> available, Set<String> tried) {
    for (final p in preferredModels) {
      if (available.contains(p) && !tried.contains(p)) return p;
    }
    for (final m in available) {
      if (!tried.contains(m) && m.contains('flash') && _isStoryModel(m)) {
        return m;
      }
    }
    return null;
  }

  static bool _isStoryModel(String m) =>
      !m.contains('preview') &&
      !m.contains('exp') &&
      !m.contains('tts') &&
      !m.contains('audio') &&
      !m.contains('image') &&
      !m.contains('embedding') &&
      !m.contains('live');

  /// Asks for JSON that follows [schema]. If the model rejects the schema
  /// (400 that is not a key problem), retries once with JSON mode only;
  /// the validator checks the shape anyway.
  Future<String> generateJson({
    required String apiKey,
    required String model,
    required String prompt,
    Map<String, dynamic>? schema,
  }) async {
    try {
      return await _generate(apiKey, model, prompt, schema);
    } on GeminiException catch (e) {
      if (schema != null && e.kind == GeminiErrorKind.server && e.detail.startsWith('400')) {
        debugPrint('Gemini rejected the JSON schema, retrying without it: '
            '${e.detail}');
        return _generate(apiKey, model, prompt, null);
      }
      rethrow;
    }
  }

  Future<String> _generate(
    String apiKey,
    String model,
    String prompt,
    Map<String, dynamic>? schema,
  ) async {
    final res = await _send(() => _http.post(
          Uri.parse('$_base/models/$model:generateContent'),
          headers: _headers(apiKey),
          body: jsonEncode({
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {'text': prompt},
                ],
              },
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
              'responseJsonSchema': ?schema,
              'temperature': 0.9,
            },
          }),
        ));
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final candidates = body['candidates'] as List?;
    final parts = (candidates?.firstOrNull as Map?)?['content']?['parts'] as List?;
    final text = parts
        ?.whereType<Map>()
        .where((p) => p['thought'] != true)
        .map((p) => p['text'])
        .whereType<String>()
        .join();
    if (text == null || text.trim().isEmpty) {
      final reason = (candidates?.firstOrNull as Map?)?['finishReason'];
      throw GeminiException(GeminiErrorKind.invalidOutput, 'empty response ($reason)');
    }
    return text;
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    final http.Response res;
    try {
      res = await call().timeout(timeout);
    } on TimeoutException {
      throw GeminiException(GeminiErrorKind.network, 'timeout');
    } on http.ClientException catch (e) {
      throw GeminiException(GeminiErrorKind.network, e.message);
    }
    if (res.statusCode == 200) return res;
    throw _errorFor(res);
  }

  static GeminiException _errorFor(http.Response res) {
    var status = '';
    var message = '';
    try {
      final err = (jsonDecode(res.body) as Map)['error'] as Map;
      status = '${err['status'] ?? ''}';
      message = '${err['message'] ?? ''}';
    } catch (_) {
      message = res.body.length > 200 ? res.body.substring(0, 200) : res.body;
    }
    final text = '$status $message'.toUpperCase();
    final code = res.statusCode;
    if (code == 401 ||
        code == 403 ||
        text.contains('API_KEY_INVALID') ||
        text.contains('API KEY NOT VALID')) {
      return GeminiException(GeminiErrorKind.invalidKey, '$code $message');
    }
    if (code == 429 || status == 'RESOURCE_EXHAUSTED') {
      return GeminiException(GeminiErrorKind.quota, '$code $message');
    }
    return GeminiException(GeminiErrorKind.server, '$code $message');
  }
}
