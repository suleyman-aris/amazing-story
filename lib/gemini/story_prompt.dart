import '../level/cefr_level.dart';
import 'story_ideas.dart';

/// Everything one generated story must satisfy (PRD §5, §6).
class StoryRequest {
  StoryRequest({
    required this.level,
    required this.genre,
    required this.review,
    required this.reinforce,
    this.newWordCount = 4,
    this.avoidAsNew = const {},
    this.idea,
    this.avoidTitles = const [],
    int? targetWords,
  }) : targetWords = targetWords ?? targetWordsFor(level);

  final CefrLevel level;

  /// daily | adventure | mystery
  final String genre;
  final int targetWords;

  /// Lemmas that must appear (role "review" / "reinforce").
  final List<String> review;
  final List<String> reinforce;
  final int newWordCount;

  /// Words the user already tracks: not to be offered as "new".
  final Set<String> avoidAsNew;

  /// Random setting / character / situation, so stories differ.
  final StoryIdea? idea;

  /// Titles of earlier stories: the new one must not repeat them.
  final List<String> avoidTitles;

  List<String> get required => [...review, ...reinforce];

  /// Models write short stories when asked for a word count alone;
  /// a fixed number of ~50-word paragraphs keeps the length closer.
  int get paragraphCount => (targetWords / 50).round().clamp(3, 7);

  /// PRD §4: 150-350 words depending on level.
  static int targetWordsFor(CefrLevel level) => switch (level) {
        CefrLevel.a1 => 150,
        CefrLevel.a2 => 180,
        CefrLevel.a2plus => 210,
        CefrLevel.b1 => 250,
        CefrLevel.b2 => 300,
        CefrLevel.c1 => 350,
      };
}

const genreNames = {
  'daily': 'daily life',
  'adventure': 'adventure',
  'mystery': 'mystery',
};

String buildStoryPrompt(StoryRequest r) {
  final b = StringBuffer()
    ..writeln('You write short English stories for a Turkish learner of English.')
    ..writeln()
    ..writeln('Story:')
    ..writeln('- CEFR level: ${r.level.code}. Use grammar and vocabulary that a '
        '${r.level.code} learner can mostly understand'
        '${r.level == CefrLevel.a2plus ? ' (upper A2, close to B1)' : ''}.')
    ..writeln('- Genre: ${genreNames[r.genre] ?? r.genre}.')
    ..writeln('- Length: about ${r.targetWords} words of story text '
        '(at least ${(r.targetWords * 0.8).round()}; shorter stories are '
        'rejected). Write exactly ${r.paragraphCount} paragraphs of about '
        '${(r.targetWords / r.paragraphCount).round()} words each, '
        'with a clear ending. Give it a short title.')
    ..writeln('- Original, natural and interesting. No violence or adult content.');
  if (r.idea != null) {
    b.writeln('- Build the story on this idea: ${r.idea}');
  }
  if (r.avoidTitles.isNotEmpty) {
    b.writeln('- The learner already read these stories. Write a completely '
        'different plot, with a different title and different characters: '
        '${r.avoidTitles.map((t) => '"$t"').join(', ')}.');
  }

  if (r.required.isNotEmpty) {
    b
      ..writeln()
      ..writeln('These words MUST each appear at least once (any inflected form '
          'is fine, e.g. "build" may appear as "built"). Use them naturally, '
          'but do not build the plot or the title around them:');
    for (final l in r.review) {
      b.writeln('- "$l" (role: "review")');
    }
    for (final l in r.reinforce) {
      b.writeln('- "$l" (role: "reinforce")');
    }
  }

  b
    ..writeln()
    ..writeln('Also include about ${r.newWordCount} NEW useful words that are '
        'slightly above the level, and mark them with role "new".');
  if (r.avoidAsNew.isNotEmpty) {
    b.writeln('Do not pick any of these as new words: '
        '${r.avoidAsNew.take(150).join(', ')}.');
  }

  b
    ..writeln()
    ..writeln('Output format (JSON only, no markdown):')
    ..writeln('{"title": string, "level": "${r.level.code}", "genre": "${r.genre}", '
        '"paragraphs": [[token, ...], ...], '
        '"translations": [[{"tr": string, "chunks": [{"en": string, '
        '"tr": string}, ...]}, ...], ...]}')
    ..writeln('Each paragraph is a list of tokens in reading order:')
    ..writeln('- One token per word. Punctuation marks are separate tokens '
        '(",", ".", "!", "?", ":", ";"). Use curly quotes “ and ” as separate '
        "tokens. Keep contractions in one token (don't, I'm).")
    ..writeln('- Content words (nouns, verbs, adjectives, adverbs, phrasal verbs) '
        'have: "surface" (exactly as in the text), "lemma" (dictionary form, '
        'lowercase; for phrasal verbs the whole verb, e.g. "look for"), '
        '"pos" (noun, verb, adjective, adverb, phrasal verb, preposition), '
        '"form" (only if inflected: "past tense", "past participle", '
        '"-ing form", "plural", "comparative", "superlative", "third person"; '
        'otherwise null), "tr_in_context" (Turkish meaning in THIS sentence), '
        '"tr_lemma" (Turkish dictionary meaning of the lemma), '
        '"ipa" (IPA of the surface word, without slashes), '
        '"role" ("new", "reinforce", "review" or null). '
        'Every content word MUST have "lemma", "tr_in_context" and "tr_lemma"; '
        'the app shows these when the learner taps the word.')
    ..writeln('- Very common function words (the, a, an, and, but, I, you, he, '
        'she, it, is, are, was, to, of, in, on, at, ...), names and '
        'punctuation have only "surface" (all other keys null).')
    ..writeln('- Joining all surfaces with spaces (no space before punctuation) '
        'must give the story text.')
    ..writeln()
    ..writeln('Also give "translations": one list per paragraph, in the same '
        'order, with one item per sentence of that paragraph (a sentence ends '
        'with ".", "!" or "?"; a closing quote after it belongs to it). Each '
        'item: "tr" (natural Turkish translation of the whole sentence) and '
        '"chunks" (the sentence split into short meaning units in English '
        'order, each {"en": exact English words, "tr": their Turkish}; '
        'joined with spaces the "en" parts give the sentence).');
  return b.toString();
}

Map<String, dynamic> _nullableString() => {
      'type': ['string', 'null'],
    };

/// JSON Schema for structured output (PRD §6).
final Map<String, dynamic> storyJsonSchema = {
  'type': 'object',
  'properties': {
    'title': {'type': 'string'},
    'level': {'type': 'string'},
    'genre': {'type': 'string'},
    'paragraphs': {
      'type': 'array',
      'items': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'surface': {'type': 'string'},
            'lemma': _nullableString(),
            'pos': _nullableString(),
            'form': _nullableString(),
            'tr_in_context': _nullableString(),
            'tr_lemma': _nullableString(),
            'ipa': _nullableString(),
            'role': {
              'type': ['string', 'null'],
              'enum': ['new', 'reinforce', 'review', null],
            },
          },
          // Every key is required (null when it does not apply). With
          // only "surface" required, the model tends to drop the
          // meanings, and the words cannot be tapped.
          'required': [
            'surface',
            'lemma',
            'pos',
            'form',
            'tr_in_context',
            'tr_lemma',
            'ipa',
            'role',
          ],
        },
      },
    },
    'translations': {
      'type': 'array',
      'items': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'tr': {'type': 'string'},
            'chunks': {
              'type': 'array',
              'items': {
                'type': 'object',
                'properties': {
                  'en': {'type': 'string'},
                  'tr': {'type': 'string'},
                },
                'required': ['en', 'tr'],
              },
            },
          },
          'required': ['tr', 'chunks'],
        },
      },
    },
  },
  'required': ['title', 'paragraphs', 'translations'],
};
