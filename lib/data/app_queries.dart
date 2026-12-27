import 'package:drift/drift.dart';

import '../story/story.dart';
import 'database.dart';

/// A tracked word with what Kelimelerim shows (PRD §7.5).
class WordEntry {
  WordEntry({required this.word, required this.forms, required this.storyCount});

  final Word word;

  /// Surface forms seen in stories (build, built).
  final List<String> forms;

  /// Finished stories the word appeared in.
  final int storyCount;
}

/// Example sentence for a word, taken from a story it appeared in.
class WordExample {
  WordExample({
    required this.tokens,
    required this.index,
    required this.storyTitle,
  });

  final List<StoryToken> tokens;

  /// Index of the word inside [tokens].
  final int index;
  final String storyTitle;
}

/// Read-only queries for Library, Kelimelerim and İlerleme.
/// Everything is computed from the local DB (PRD §7.6).
class AppQueries {
  AppQueries(this._db);

  final AppDatabase _db;

  /// Ready stories (oldest first) and read stories (newest first).
  Future<({List<StoryRow> ready, List<StoryRow> read})> stories() async {
    final ready = await (_db.select(_db.stories)
          ..where((s) => s.status.equals('ready'))
          ..orderBy([(s) => OrderingTerm.asc(s.id)]))
        .get();
    final read = await (_db.select(_db.stories)
          ..where((s) => s.status.equals('read'))
          ..orderBy([
            (s) => OrderingTerm.desc(s.finishedAt),
            (s) => OrderingTerm.desc(s.id),
          ]))
        .get();
    return (ready: ready, read: read);
  }

  /// All tracked words, alphabetical.
  Future<List<WordEntry>> words() async {
    final words = await (_db.select(_db.words)
          ..orderBy([(w) => OrderingTerm.asc(w.lemma)]))
        .get();
    final forms = <String, List<String>>{};
    for (final f in await _db.select(_db.wordForms).get()) {
      forms.putIfAbsent(f.lemma, () => []).add(f.surface);
    }
    final c = _db.storyWords.storyId.count();
    final q = _db.selectOnly(_db.storyWords)
      ..addColumns([_db.storyWords.lemma, c])
      ..groupBy([_db.storyWords.lemma]);
    final counts = {
      for (final r in await q.get())
        r.read(_db.storyWords.lemma)!: r.read(c) ?? 0,
    };
    return [
      for (final w in words)
        WordEntry(
          word: w,
          forms: (forms[w.lemma] ?? [])..sort(),
          storyCount: counts[w.lemma] ?? 0,
        ),
    ];
  }

  /// Sentence from the newest story where [lemma] appeared; a story
  /// where it was tapped is preferred.
  Future<WordExample?> exampleFor(String lemma) async {
    final q = _db.select(_db.storyWords).join([
      innerJoin(_db.stories, _db.stories.id.equalsExp(_db.storyWords.storyId)),
    ])
      ..where(_db.storyWords.lemma.equals(lemma))
      ..orderBy([
        OrderingTerm.desc(_db.storyWords.clicked),
        OrderingTerm.desc(_db.stories.id),
      ])
      ..limit(1);
    final row = await q.getSingleOrNull();
    if (row == null) return null;
    final storyRow = row.readTable(_db.stories);
    final story = Story.fromJsonString(storyRow.json);
    for (var p = 0; p < story.paragraphs.length; p++) {
      final tokens = story.paragraphs[p];
      for (var t = 0; t < tokens.length; t++) {
        if (tokens[t].lemma == lemma) {
          final (sentence, index) = story.sentenceAt(p, t);
          return WordExample(
            tokens: sentence,
            index: index,
            storyTitle: story.title,
          );
        }
      }
    }
    return null;
  }

  /// Calendar days keyed by yyyy-MM-dd.
  Future<Map<String, ReadingDay>> readingDays() async => {
        for (final d in await _db.select(_db.readingDays).get()) d.date: d,
      };

  Future<List<LevelHistoryData>> levelHistory() =>
      (_db.select(_db.levelHistory)
            ..orderBy([(l) => OrderingTerm.desc(l.date)]))
          .get();

  /// Total finished stories and total reading time in seconds.
  Future<({int stories, int seconds})> readingTotals() async {
    final c = _db.stories.id.count();
    final s = _db.stories.readSeconds.sum();
    final q = _db.selectOnly(_db.stories)
      ..addColumns([c, s])
      ..where(_db.stories.status.equals('read'));
    final r = await q.getSingle();
    return (stories: r.read(c) ?? 0, seconds: r.read(s) ?? 0);
  }
}
