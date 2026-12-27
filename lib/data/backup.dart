import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

/// Why an import was refused. Nothing is changed in that case.
class BackupException implements Exception {
  BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Counts shown before / after an import.
typedef BackupSummary = ({int stories, int words, int days});

/// Backup file (PRD §3, §7.8): every table as JSON, calendar history
/// included. The Gemini API key is not in the DB (secure storage), so
/// it is never in a backup.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const app = 'hikaye_ingilizce';
  static const format = 1;

  Future<String> export({DateTime? now}) async {
    final data = {
      'app': app,
      'format': format,
      'schema': _db.schemaVersion,
      'exportedAt': (now ?? DateTime.now()).toIso8601String(),
      'tables': {
        'words': [for (final r in await _db.select(_db.words).get()) r.toJson()],
        'word_forms': [
          for (final r in await _db.select(_db.wordForms).get()) r.toJson(),
        ],
        'stories': [
          for (final r in await _db.select(_db.stories).get()) r.toJson(),
        ],
        'story_words': [
          for (final r in await _db.select(_db.storyWords).get()) r.toJson(),
        ],
        'reading_days': [
          for (final r in await _db.select(_db.readingDays).get()) r.toJson(),
        ],
        'level_history': [
          for (final r in await _db.select(_db.levelHistory).get()) r.toJson(),
        ],
        'settings': [
          for (final r in await _db.select(_db.settings).get()) r.toJson(),
        ],
      },
    };
    return const JsonEncoder.withIndent(' ').convert(data);
  }

  /// File name with the date, e.g. hikaye_yedek_2026-12-16.json
  static String fileName(DateTime now) =>
      'hikaye_yedek_${now.year}-${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}.json';

  /// Reads and checks a backup without touching the DB.
  BackupSummary inspect(String raw) {
    final t = _parse(raw);
    return (
      stories: t.stories.length,
      words: t.words.length,
      days: t.days.length,
    );
  }

  /// Replaces ALL current data with the backup, in one transaction.
  /// Throws [BackupException] (and changes nothing) if the file is bad.
  Future<BackupSummary> import(String raw) async {
    final t = _parse(raw);
    await _db.transaction(() async {
      // Children first (foreign keys).
      await _db.delete(_db.storyWords).go();
      await _db.delete(_db.wordForms).go();
      await _db.delete(_db.words).go();
      await _db.delete(_db.stories).go();
      await _db.delete(_db.readingDays).go();
      await _db.delete(_db.levelHistory).go();
      await _db.delete(_db.settings).go();
      await _db.batch((b) {
        b.insertAll(_db.stories, t.stories);
        b.insertAll(_db.words, t.words);
        b.insertAll(_db.wordForms, t.forms);
        b.insertAll(_db.storyWords, t.storyWords);
        b.insertAll(_db.readingDays, t.days);
        b.insertAll(_db.levelHistory, t.levels);
        b.insertAll(_db.settings, t.settings);
      });
    });
    return (stories: t.stories.length, words: t.words.length, days: t.days.length);
  }

  _Tables _parse(String raw) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } catch (_) {
      throw BackupException('Dosya okunamadı: JSON değil.');
    }
    if (json is! Map || json['app'] != app) {
      throw BackupException('Bu dosya bu uygulamanın yedeği değil.');
    }
    final f = json['format'];
    if (f is! int || f > format) {
      throw BackupException(
          'Bu yedek uygulamanın daha yeni bir sürümüyle alınmış.');
    }
    final tables = json['tables'];
    if (tables is! Map) throw BackupException('Yedek dosyası bozuk.');

    List<T> rows<T>(String name, T Function(Map<String, dynamic>) from) {
      final list = tables[name] ?? const [];
      if (list is! List) throw BackupException('Yedekte "$name" bozuk.');
      try {
        return [for (final r in list) from(Map<String, dynamic>.from(r as Map))];
      } catch (_) {
        throw BackupException('Yedekte "$name" bozuk.');
      }
    }

    return _Tables(
      words: rows('words', Word.fromJson),
      forms: rows('word_forms', WordForm.fromJson),
      stories: rows('stories', StoryRow.fromJson),
      storyWords: rows('story_words', StoryWord.fromJson),
      days: rows('reading_days', ReadingDay.fromJson),
      levels: rows('level_history', LevelHistoryData.fromJson),
      settings: rows('settings', Setting.fromJson),
    );
  }
}

class _Tables {
  _Tables({
    required this.words,
    required this.forms,
    required this.stories,
    required this.storyWords,
    required this.days,
    required this.levels,
    required this.settings,
  });

  final List<Insertable<Word>> words;
  final List<Insertable<WordForm>> forms;
  final List<Insertable<StoryRow>> stories;
  final List<Insertable<StoryWord>> storyWords;
  final List<Insertable<ReadingDay>> days;
  final List<Insertable<LevelHistoryData>> levels;
  final List<Insertable<Setting>> settings;
}
