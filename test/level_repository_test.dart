import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/data/database.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/level/level_repository.dart';

void main() {
  late AppDatabase db;
  late LevelRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LevelRepository(db);
  });
  tearDown(() => db.close());

  test('no level on first launch', () async {
    expect(await repo.current(), isNull);
  });

  test('saves level and writes history', () async {
    await repo.set(CefrLevel.a2plus, LevelSource.test);
    await repo.set(CefrLevel.b1, LevelSource.manual);

    expect(await repo.current(), CefrLevel.b1);
    final history = await db.select(db.levelHistory).get();
    expect(history.map((h) => '${h.level}/${h.source}'),
        ['A2+/test', 'B1/manual']);
  });
}
