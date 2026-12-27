import '../data/database.dart';
import 'cefr_level.dart';

/// Reads and writes the user's current level. Every change is also
/// recorded in level_history (shown later on the Progress screen).
class LevelRepository {
  LevelRepository(this._db);

  final AppDatabase _db;
  static const _key = 'level';

  /// null means the level test was never completed (first launch).
  Future<CefrLevel?> current() async {
    final code = await _db.getSetting(_key);
    return code == null ? null : CefrLevel.fromCode(code);
  }

  Future<void> set(CefrLevel level, LevelSource source) =>
      _db.transaction(() async {
        await _db.setSetting(_key, level.code);
        await _db.into(_db.levelHistory).insert(
              LevelHistoryCompanion.insert(
                level: level.code,
                source: source.name,
              ),
            );
      });
}
