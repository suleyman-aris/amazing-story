import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Tracked unit is the lemma (PRD §5).
class Words extends Table {
  TextColumn get lemma => text()();
  TextColumn get trLemma => text().withDefault(const Constant(''))();
  /// WordState.name: learning, reinforcing, learned, review
  TextColumn get state => text().withDefault(const Constant('learning'))();
  IntColumn get clickCount => integer().withDefault(const Constant(0))();
  IntColumn get lastClickedStoryId => integer().nullable()();
  /// Completed stories where the word appeared and was NOT clicked, in a row.
  IntColumn get appearancesSinceClick =>
      integer().withDefault(const Constant(0))();
  /// Total finished-story count at the moment the word became Learned.
  IntColumn get learnedAtStoryCount => integer().nullable()();
  DateTimeColumn get firstSeenAt => dateTime().withDefault(currentDateAndTime)();
  /// When the word last became Learned (weekly chart on Progress).
  DateTimeColumn get learnedAt => dateTime().nullable()();
  /// True once the word passed its Review: stays Learned for good.
  BoolColumn get reviewDone => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {lemma};
}

/// Surface forms seen for a lemma (built, building -> build).
class WordForms extends Table {
  TextColumn get lemma => text().references(Words, #lemma)();
  TextColumn get surface => text()();

  @override
  Set<Column> get primaryKey => {lemma, surface};
}

@DataClassName('StoryRow') // `Story` is the parsed story model.
class Stories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get level => text()();
  TextColumn get genre => text()();
  /// Raw story JSON (PRD §6).
  TextColumn get json => text()();
  /// ready | read
  TextColumn get status => text().withDefault(const Constant('ready'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  IntColumn get readSeconds => integer().withDefault(const Constant(0))();
  /// tooEasy | tooHard | null
  TextColumn get feedback => text().nullable()();
}

class StoryWords extends Table {
  IntColumn get storyId => integer().references(Stories, #id)();
  TextColumn get lemma => text()();
  /// new | reinforce | review | '' (plain)
  TextColumn get role => text().withDefault(const Constant(''))();
  BoolColumn get clicked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {storyId, lemma};
}

class ReadingDays extends Table {
  /// Local date as yyyy-MM-dd (day changes at local midnight, PRD §8).
  TextColumn get date => text()();
  IntColumn get storiesFinished => integer().withDefault(const Constant(0))();
  IntColumn get wordsClicked => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {date};
}

class LevelHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  TextColumn get level => text()();
  /// test | manual | feedback
  TextColumn get source => text()();
}

/// Simple key-value settings (tts_speed, theme, level).
/// The API key is NOT stored here; it lives in flutter_secure_storage.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Downloaded English audio (dictionary recordings, Gemini speech),
/// kept so it plays again offline. Not part of backups (re-downloadable).
@DataClassName('AudioClipRow')
class AudioClips extends Table {
  /// `word:<lemma>` or `speech:<hash>`
  TextColumn get key => text()();
  BlobColumn get bytes => blob()();
  TextColumn get mime => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Words,
    WordForms,
    Stories,
    StoryWords,
    ReadingDays,
    LevelHistory,
    Settings,
    AudioClips,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ??
            driftDatabase(
              name: 'hikaye_ingilizce',
              // Only used in the browser (Chrome preview). Both files are
              // in web/, copied from the drift package.
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(words, words.learnedAt);
            await m.addColumn(words, words.reviewDone);
            await m.addColumn(stories, stories.feedback);
          }
          if (from < 3) {
            await m.createTable(audioClips);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<String?> getSetting(String key) async {
    final row = await (select(settings)..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) =>
      into(settings).insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: value),
      );
}
