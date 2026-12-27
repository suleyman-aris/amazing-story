import 'dart:convert';

import '../story/story.dart';
import 'story_prompt.dart';

class StoryValidationException implements Exception {
  StoryValidationException(this.problems);

  final List<String> problems;

  @override
  String toString() => 'Invalid story: ${problems.join('; ')}';
}

/// Checks and cleans a generated story (PRD §6 step 3).
///
/// Rejects (→ retry): not JSON, wrong shape, too short, a required word
/// missing. Quietly fixes small things: punctuation glued to words,
/// straight quotes, words without Turkish meaning (made non-tappable),
/// roles (set from our own plan, not trusted from the model).
Story validateStory(String raw, StoryRequest r) {
  final Map<String, dynamic> json;
  try {
    json = jsonDecode(_stripFences(raw)) as Map<String, dynamic>;
  } catch (_) {
    throw StoryValidationException(['response is not a JSON object']);
  }

  final rawParagraphs = json['paragraphs'];
  if (rawParagraphs is! List || rawParagraphs.isEmpty) {
    throw StoryValidationException(['no paragraphs']);
  }

  final review = r.review.map((l) => l.toLowerCase()).toSet();
  final reinforce = r.reinforce.map((l) => l.toLowerCase()).toSet();
  final avoid = r.avoidAsNew.map((l) => l.toLowerCase()).toSet();

  final rawTranslations =
      json['translations'] is List ? json['translations'] as List : const [];
  final paragraphs = <List<StoryToken>>[];
  final translations = <List<SentenceTranslation>>[];
  for (var pi = 0; pi < rawParagraphs.length; pi++) {
    final p = rawParagraphs[pi];
    if (p is! List) continue;
    final tokens = <StoryToken>[];
    for (final t in p) {
      if (t is! Map<String, dynamic>) continue;
      final StoryToken token;
      try {
        token = StoryToken.fromJson(t);
      } catch (_) {
        continue;
      }
      if (token.surface.trim().isEmpty) continue;
      tokens.addAll(_splitPunctuation(token));
    }
    final cleaned = _fixQuotes([
      for (final t in tokens) _fixToken(t, review, reinforce, avoid),
    ]);
    if (cleaned.isNotEmpty) {
      paragraphs.add(cleaned);
      // Sentence translations are a help, not a must: a paragraph whose
      // count does not match its sentences simply has none.
      translations.add(Story.alignTranslations(
          cleaned, pi < rawTranslations.length ? rawTranslations[pi] : null));
    }
  }
  if (paragraphs.isEmpty) {
    throw StoryValidationException(['no paragraphs']);
  }

  final title = (json['title'] is String && (json['title'] as String).trim().isNotEmpty)
      ? (json['title'] as String).trim()
      : 'Untitled';
  final story = Story(
    title: title,
    level: r.level.code,
    genre: r.genre,
    paragraphs: paragraphs,
    translations: translations,
  );

  final problems = <String>[];
  String norm(String t) => t.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  if (r.avoidTitles.any((t) => norm(t) == norm(title))) {
    problems.add('the title "$title" was already used: write a new story '
        'with a different plot and title');
  }
  final minWords = (r.targetWords * 0.5).round();
  if (story.wordCount < minWords) {
    problems.add('too short: ${story.wordCount} words, need about ${r.targetWords}');
  }
  // Required words must be tappable (lemma + meaning), not just present.
  final lemmas = story.allTokens
      .where((t) => t.isTappable)
      .expand((t) => [t.lemma!, t.surface.toLowerCase()])
      .toSet();
  final missing = r.required.where((l) => !lemmas.contains(l.toLowerCase()));
  if (missing.isNotEmpty) {
    problems.add('missing required words (each needs "lemma" and '
        '"tr_in_context"): ${missing.join(', ')}');
  }
  final coverage = tappableShare(story);
  if (coverage < minTappableShare) {
    problems.add('only ${(coverage * 100).round()}% of the words have a '
        'Turkish meaning; every content word needs "lemma", '
        '"tr_in_context" and "tr_lemma"');
  }
  if (problems.isNotEmpty) throw StoryValidationException(problems);
  return story;
}

/// Below this share of tappable words the story is rejected: the model
/// left out the meanings. A normal A2 story has about 40%.
const minTappableShare = 0.15;

/// Share of word tokens (not punctuation) that have a Turkish meaning.
double tappableShare(Story story) => story.tappableShare;

String _stripFences(String s) {
  var t = s.trim();
  if (t.startsWith('```')) {
    t = t.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
    t = t.replaceFirst(RegExp(r'\s*```$'), '');
  }
  return t;
}

const _leading = {'“', '"', '(', '‘'};
const _trailing = {',', '.', '!', '?', ';', ':', '”', '"', ')', '’', '…'};
final _wordChar = RegExp(r'\w', unicode: true);

/// "home," → "home" + ","  /  “Hello → “ + Hello
List<StoryToken> _splitPunctuation(StoryToken t) {
  final s = t.surface.trim();
  if (!_wordChar.hasMatch(s)) return [StoryToken(surface: s)];
  var start = 0;
  var end = s.length;
  while (start < end && _leading.contains(s[start])) {
    start++;
  }
  while (end > start && _trailing.contains(s[end - 1])) {
    end--;
  }
  if (start == 0 && end == s.length) return [t];
  return [
    for (var i = 0; i < start; i++) StoryToken(surface: s[i]),
    StoryToken(
      surface: s.substring(start, end),
      lemma: t.lemma,
      pos: t.pos,
      form: t.form,
      trInContext: t.trInContext,
      trLemma: t.trLemma,
      role: t.role,
      ipa: t.ipa,
    ),
    for (var i = end; i < s.length; i++) StoryToken(surface: s[i]),
  ];
}

StoryToken _fixToken(
  StoryToken t,
  Set<String> review,
  Set<String> reinforce,
  Set<String> avoid,
) {
  final lemma = t.lemma?.trim().toLowerCase();
  final trCtx = t.trInContext ?? t.trLemma;
  final trLemma = t.trLemma ?? t.trInContext;
  // No meaning → the popup would be empty: keep it as plain text.
  if (lemma == null || lemma.isEmpty || trCtx == null) {
    return StoryToken(surface: t.surface);
  }
  final role = review.contains(lemma)
      ? 'review'
      : reinforce.contains(lemma)
          ? 'reinforce'
          : (t.role == 'new' && !avoid.contains(lemma))
              ? 'new'
              : '';
  return StoryToken(
    surface: t.surface,
    lemma: lemma,
    pos: t.pos,
    form: t.form,
    trInContext: trCtx,
    trLemma: trLemma,
    role: role,
    ipa: t.ipa?.replaceAll('/', ''),
  );
}

/// Straight double quotes → “ ” (alternating within a paragraph).
List<StoryToken> _fixQuotes(List<StoryToken> tokens) {
  var open = false;
  return [
    for (final t in tokens)
      if (t.surface == '"')
        StoryToken(surface: (open = !open) ? '“' : '”')
      else
        t,
  ];
}
