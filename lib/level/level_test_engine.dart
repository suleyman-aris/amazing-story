import 'dart:math';

import 'cefr_level.dart';
import 'question_bank.dart';

/// A question as shown on screen: options shuffled.
class PresentedQuestion {
  PresentedQuestion(this.question, this.options, this.correctIndex);

  final TestQuestion question;
  final List<String> options;
  final int correctIndex;
}

class AnsweredQuestion {
  AnsweredQuestion(this.question, {required this.correct, required this.skipped});

  final TestQuestion question;
  final bool correct;
  final bool skipped;
}

/// Adaptive level test (PRD §4).
///
/// - Starts around A2.
/// - Correct answer: next question one level harder.
///   Wrong answer or "Bilmiyorum": one level easier.
/// - Estimate: the highest level with at least 2 answers and
///   ≥ 60% correct there.
/// - Ends after [maxQuestions], or earlier once at least [minQuestions]
///   were answered and the estimate stayed the same for the last
///   [stableWindow] answers.
class LevelTestEngine {
  LevelTestEngine({
    required this.bank,
    Random? random,
    this.maxQuestions = 22,
    this.minQuestions = 12,
    this.stableWindow = 6,
    CefrLevel start = CefrLevel.a2,
  })  : _random = random ?? Random(),
        _target = start;

  final List<TestQuestion> bank;
  final Random _random;
  final int maxQuestions;
  final int minQuestions;
  final int stableWindow;

  static const _passRate = 0.6;
  static const _minAttempts = 2;

  CefrLevel _target;
  final _used = <String>{};
  final _answers = <AnsweredQuestion>[];
  final _estimates = <CefrLevel>[];
  PresentedQuestion? _current;

  List<AnsweredQuestion> get answers => List.unmodifiable(_answers);
  PresentedQuestion? get current => _current;
  int get answeredCount => _answers.length;

  bool get isFinished {
    if (_answers.length >= maxQuestions) return true;
    if (_used.length >= bank.length) return true;
    if (_answers.length >= minQuestions && _estimates.length >= stableWindow) {
      final last = _estimates.sublist(_estimates.length - stableWindow);
      if (last.every((e) => e == last.first)) return true;
    }
    return false;
  }

  /// Current estimate of the user's level.
  CefrLevel get result {
    var best = CefrLevel.values.first;
    for (final level in CefrLevel.values) {
      final atLevel = _answers.where((a) => a.question.level == level).toList();
      if (atLevel.length < _minAttempts) continue;
      final correct = atLevel.where((a) => a.correct).length;
      if (correct / atLevel.length >= _passRate) best = level;
    }
    return best;
  }

  PresentedQuestion next() {
    if (_current != null) return _current!;
    if (isFinished) throw StateError('Test is finished');

    final q = _pick();
    _used.add(q.id);
    final order = List<int>.generate(q.options.length, (i) => i)
      ..shuffle(_random);
    _current = PresentedQuestion(
      q,
      [for (final i in order) q.options[i]],
      order.indexOf(0), // options[0] is always the correct one in the bank
    );
    return _current!;
  }

  /// [choice] is the index in the shuffled options, or null for
  /// "Bilmiyorum, geç".
  void answer(int? choice) {
    final cur = _current;
    if (cur == null) throw StateError('No question to answer');
    _current = null;

    final correct = choice != null && choice == cur.correctIndex;
    _answers.add(
      AnsweredQuestion(cur.question, correct: correct, skipped: choice == null),
    );

    final nextIndex = cur.question.level.index + (correct ? 1 : -1);
    _target = CefrLevel.values[nextIndex.clamp(0, CefrLevel.values.length - 1)];
    _estimates.add(result);
  }

  /// Unused question closest to the target level, avoiding the same
  /// question type twice in a row when possible.
  TestQuestion _pick() {
    final lastType = _answers.isEmpty ? null : _answers.last.question.type;
    final levels = [...CefrLevel.values]..sort((a, b) {
        final d = (a.index - _target.index)
            .abs()
            .compareTo((b.index - _target.index).abs());
        return d != 0 ? d : a.index.compareTo(b.index);
      });

    for (final level in levels) {
      final pool = bank
          .where((q) => q.level == level && !_used.contains(q.id))
          .toList();
      if (pool.isEmpty) continue;
      final varied = pool.where((q) => q.type != lastType).toList();
      final from = varied.isNotEmpty ? varied : pool;
      return from[_random.nextInt(from.length)];
    }
    throw StateError('Question bank is empty');
  }
}
