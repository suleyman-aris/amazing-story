import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/level/cefr_level.dart';
import 'package:hikaye_ingilizce/level/level_test_engine.dart';
import 'package:hikaye_ingilizce/level/question_bank.dart';

/// Simulated user: answers correctly iff the question is at or below
/// [trueLevel]. Otherwise presses "Bilmiyorum" (skip) or picks a wrong one.
LevelTestEngine runSimulated(CefrLevel trueLevel, {int seed = 1, bool skip = false}) {
  final engine = LevelTestEngine(bank: questionBank, random: Random(seed));
  while (!engine.isFinished) {
    final q = engine.next();
    if (q.question.level.index <= trueLevel.index) {
      engine.answer(q.correctIndex);
    } else {
      engine.answer(skip ? null : (q.correctIndex + 1) % q.options.length);
    }
  }
  return engine;
}

void main() {
  group('question bank', () {
    test('size is within PRD range (60-80)', () {
      expect(questionBank.length, inInclusiveRange(60, 80));
    });

    test('ids are unique', () {
      final ids = questionBank.map((q) => q.id).toSet();
      expect(ids.length, questionBank.length);
    });

    test('every question has 4 different options', () {
      for (final q in questionBank) {
        expect(q.options.length, 4, reason: q.id);
        expect(q.options.toSet().length, 4, reason: q.id);
      }
    });

    test('every level has enough questions of every type', () {
      for (final level in CefrLevel.values) {
        final atLevel = questionBank.where((q) => q.level == level);
        expect(atLevel.length, greaterThanOrEqualTo(10), reason: level.code);
        for (final type in QuestionType.values) {
          expect(atLevel.where((q) => q.type == type), isNotEmpty,
              reason: '${level.code} ${type.name}');
        }
      }
    });
  });

  group('adaptive engine', () {
    test('first question is around A2', () {
      final engine = LevelTestEngine(bank: questionBank, random: Random(0));
      expect(engine.next().question.level, CefrLevel.a2);
    });

    test('correct answer makes the next question harder', () {
      final engine = LevelTestEngine(bank: questionBank, random: Random(0));
      engine.answer(engine.next().correctIndex);
      expect(engine.next().question.level, CefrLevel.a2plus);
    });

    test('"Bilmiyorum" makes the next question easier', () {
      final engine = LevelTestEngine(bank: questionBank, random: Random(0));
      engine.next();
      engine.answer(null);
      expect(engine.next().question.level, CefrLevel.a1);
      expect(engine.answers.single.skipped, isTrue);
      expect(engine.answers.single.correct, isFalse);
    });

    test('displayed options keep the correct answer', () {
      final engine = LevelTestEngine(bank: questionBank, random: Random(3));
      for (var i = 0; i < 10; i++) {
        final p = engine.next();
        expect(p.options[p.correctIndex], p.question.correctAnswer);
        engine.answer(p.correctIndex);
      }
    });

    test('no question is asked twice', () {
      final engine = runSimulated(CefrLevel.b1, seed: 7);
      final ids = engine.answers.map((a) => a.question.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    for (final level in CefrLevel.values) {
      test('finds ${level.code} for a ${level.code} user', () {
        for (var seed = 0; seed < 5; seed++) {
          expect(runSimulated(level, seed: seed).result, level);
          expect(runSimulated(level, seed: seed, skip: true).result, level);
        }
      });
    }

    test('stable result ends the test early, never above 22 questions', () {
      final engine = runSimulated(CefrLevel.b1);
      expect(engine.answeredCount, lessThan(22));
      expect(engine.answeredCount, greaterThanOrEqualTo(12));
    });

    test('an inconsistent user still stops at 22 questions', () {
      final engine = LevelTestEngine(bank: questionBank, random: Random(1));
      var n = 0;
      while (!engine.isFinished) {
        final q = engine.next();
        // Right on every 3rd question only: estimate keeps moving.
        engine.answer(n++ % 3 == 0 ? q.correctIndex : null);
      }
      expect(engine.answeredCount, lessThanOrEqualTo(22));
    });
  });
}
