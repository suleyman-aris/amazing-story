import 'dart:convert';

/// One token of a story (PRD §6). Words with a [lemma] are tappable.
/// Punctuation and very common words come as plain tokens (lemma null).
class StoryToken {
  const StoryToken({
    required this.surface,
    this.lemma,
    this.pos,
    this.form,
    this.trInContext,
    this.trLemma,
    this.role = '',
    this.ipa,
  });

  factory StoryToken.fromJson(Map<String, dynamic> j) => StoryToken(
        surface: j['surface'] as String,
        lemma: _str(j['lemma']),
        pos: _str(j['pos']),
        form: _str(j['form']),
        trInContext: _str(j['tr_in_context']),
        trLemma: _str(j['tr_lemma']),
        role: _str(j['role']) ?? '',
        ipa: _str(j['ipa']),
      );

  final String surface;
  final String? lemma;
  final String? pos;

  /// Inflection, e.g. "past tense". Null for the base form.
  final String? form;
  final String? trInContext;
  final String? trLemma;

  /// new | reinforce | review | '' (plain word)
  final String role;

  /// Pronunciation of [surface], e.g. "sɜːrtʃt". Optional.
  final String? ipa;

  bool get isTappable => lemma != null;

  /// Words placed on purpose for learning: shown underlined.
  bool get isTarget => role.isNotEmpty;

  /// True when the popup should show the "Kök hali" row.
  bool get isInflected =>
      lemma != null && surface.toLowerCase() != lemma!.toLowerCase();

  Map<String, dynamic> toJson() => {
        'surface': surface,
        if (lemma != null) 'lemma': lemma,
        if (pos != null) 'pos': pos,
        if (form != null) 'form': form,
        if (trInContext != null) 'tr_in_context': trInContext,
        if (trLemma != null) 'tr_lemma': trLemma,
        if (role.isNotEmpty) 'role': role,
        if (ipa != null) 'ipa': ipa,
      };

  static String? _str(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }
}

/// Turkish translation of one sentence, shown on a long press: the whole
/// sentence and its meaning chunks (English → Turkish), in order.
class SentenceTranslation {
  const SentenceTranslation({required this.tr, this.chunks = const []});

  /// Null when [j] is not a usable translation.
  static SentenceTranslation? fromJson(Object? j) {
    if (j is! Map) return null;
    final tr = j['tr'];
    if (tr is! String || tr.trim().isEmpty) return null;
    return SentenceTranslation(tr: tr.trim(), chunks: [
      for (final c in (j['chunks'] is List ? j['chunks'] as List : const []))
        if (c is Map &&
            c['en'] is String &&
            c['tr'] is String &&
            (c['en'] as String).trim().isNotEmpty)
          ((c['en'] as String).trim(), (c['tr'] as String).trim()),
    ]);
  }

  final String tr;
  final List<(String, String)> chunks;

  Map<String, dynamic> toJson() => {
        'tr': tr,
        'chunks': [
          for (final (en, tr) in chunks) {'en': en, 'tr': tr},
        ],
      };
}

class Story {
  const Story({
    required this.title,
    required this.level,
    required this.genre,
    required this.paragraphs,
    this.translations = const [],
  });

  factory Story.fromJson(Map<String, dynamic> j) {
    final paragraphs = [
      for (final p in j['paragraphs'] as List)
        [
          for (final t in p as List)
            StoryToken.fromJson(t as Map<String, dynamic>),
        ],
    ];
    final raw = j['translations'] is List ? j['translations'] as List : const [];
    return Story(
      title: j['title'] as String,
      level: j['level'] as String,
      genre: j['genre'] as String,
      paragraphs: paragraphs,
      translations: [
        for (var p = 0; p < paragraphs.length; p++)
          alignTranslations(paragraphs[p], p < raw.length ? raw[p] : null),
      ],
    );
  }

  /// The translations of one paragraph, kept only when there is exactly
  /// one per sentence; otherwise none (a wrong one is worse than none).
  static List<SentenceTranslation> alignTranslations(
      List<StoryToken> paragraph, Object? raw) {
    if (raw is! List) return const [];
    final list = [for (final r in raw) SentenceTranslation.fromJson(r)];
    if (list.length != sentenceRangesOf(paragraph).length ||
        list.contains(null)) {
      return const [];
    }
    return list.cast<SentenceTranslation>();
  }

  factory Story.fromJsonString(String s) =>
      Story.fromJson(jsonDecode(s) as Map<String, dynamic>);

  final String title;
  final String level;
  final String genre;
  final List<List<StoryToken>> paragraphs;

  /// Per paragraph, one translation per sentence; empty for a paragraph
  /// (or a whole older story) without translations.
  final List<List<SentenceTranslation>> translations;

  bool get hasTranslations => translations.any((p) => p.isNotEmpty);

  /// Sentence s of paragraph p, or null if it has no translation.
  SentenceTranslation? translationOf(int p, int s) =>
      p < translations.length && s < translations[p].length
          ? translations[p][s]
          : null;

  Map<String, dynamic> toJson() => {
        'title': title,
        'level': level,
        'genre': genre,
        'paragraphs': [
          for (final p in paragraphs) [for (final t in p) t.toJson()],
        ],
        if (hasTranslations)
          'translations': [
            for (final p in translations) [for (final s in p) s.toJson()],
          ],
      };

  static const genreLabels = {
    'daily': 'Günlük hayat',
    'adventure': 'Macera',
    'mystery': 'Gizem',
  };

  String get genreLabel => genreLabels[genre] ?? genre;

  Iterable<StoryToken> get allTokens => paragraphs.expand((p) => p);

  int get wordCount =>
      allTokens.where((t) => RegExp(r'\w').hasMatch(t.surface)).length;

  /// About 120 words per minute for a learner, at least 1 minute.
  /// Share of word tokens (not punctuation) that can be tapped, i.e.
  /// have a Turkish meaning. A normal story has about 40%.
  double get tappableShare {
    final words =
        allTokens.where((t) => RegExp(r'\w').hasMatch(t.surface)).toList();
    if (words.isEmpty) return 0;
    return words.where((t) => t.isTappable).length / words.length;
  }

  int get readingMinutes => (wordCount / 120).ceil().clamp(1, 99);

  int get newWordCount => allTokens
      .where((t) => t.role == 'new' && t.lemma != null)
      .map((t) => t.lemma)
      .toSet()
      .length;

  /// Full text for TTS, paragraphs separated by a newline.
  String get plainText => paragraphs.map(joinTokens).join('\n');

  /// Tokens of the sentence that contains paragraphs[p][t], and the index
  /// of that token inside the returned list.
  (List<StoryToken>, int) sentenceAt(int p, int t) {
    final tokens = paragraphs[p];
    var start = t;
    while (start > 0 && !_endsSentence(tokens[start - 1])) {
      start--;
    }
    // A closing quote right after the end mark belongs to the previous one.
    if (start < t && _isClosingQuote(tokens[start])) start++;
    var end = t;
    while (end < tokens.length - 1 && !_endsSentence(tokens[end])) {
      end++;
    }
    if (end + 1 < tokens.length && _isClosingQuote(tokens[end + 1])) end++;
    return (tokens.sublist(start, end + 1), t - start);
  }

  /// Token ranges [start, end] (inclusive) of the sentences of paragraph
  /// [p], split like [sentenceAt].
  List<(int, int)> sentenceRanges(int p) => sentenceRangesOf(paragraphs[p]);

  static List<(int, int)> sentenceRangesOf(List<StoryToken> tokens) {
    final out = <(int, int)>[];
    var start = 0;
    for (var i = 0; i < tokens.length; i++) {
      if (!_endsSentence(tokens[i])) continue;
      var end = i;
      while (end + 1 < tokens.length && _isClosingQuote(tokens[end + 1])) {
        end++;
      }
      out.add((start, end));
      start = end + 1;
      i = end;
    }
    if (start < tokens.length) out.add((start, tokens.length - 1));
    return out;
  }

  /// Index of the sentence of paragraph [p] that holds token [t].
  int sentenceIndexOf(int p, int t) {
    final ranges = sentenceRanges(p);
    for (var i = 0; i < ranges.length; i++) {
      if (t <= ranges[i].$2) return i;
    }
    return ranges.length - 1;
  }

  static bool _endsSentence(StoryToken t) =>
      const {'.', '!', '?'}.contains(t.surface);

  static bool _isClosingQuote(StoryToken t) => t.surface == '”';

  /// Whether a space goes before [cur] when it follows [prev].
  static bool needsSpaceBefore(StoryToken? prev, StoryToken cur) {
    if (prev == null) return false;
    const noSpaceBefore = {',', '.', '!', '?', ';', ':', '”', ')', '…'};
    const noSpaceAfter = {'“', '('};
    if (noSpaceBefore.contains(cur.surface)) return false;
    if (cur.surface.startsWith("'")) return false; // 's, 're ...
    if (noSpaceAfter.contains(prev.surface)) return false;
    return true;
  }

  static String joinTokens(List<StoryToken> tokens) {
    final b = StringBuffer();
    StoryToken? prev;
    for (final t in tokens) {
      if (needsSpaceBefore(prev, t)) b.write(' ');
      b.write(t.surface);
      prev = t;
    }
    return b.toString();
  }
}
