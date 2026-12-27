import 'package:flutter/material.dart';

import '../../level/cefr_level.dart';
import '../../level/level_test_engine.dart';
import '../../level/question_bank.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'level_flow.dart';
import 'level_result_screen.dart';

/// Question screen (PRD §7.7). The level name is never shown here.
class LevelTestScreen extends StatefulWidget {
  const LevelTestScreen({super.key, required this.firstRun});

  /// True on first launch: the test is required before using the app.
  final bool firstRun;

  @override
  State<LevelTestScreen> createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen> {
  final _engine = LevelTestEngine(bank: questionBank);
  late PresentedQuestion _question = _engine.next();
  int? _selected;

  void _submit(int? choice) {
    _engine.answer(choice);
    if (_engine.isFinished) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LevelResultScreen(
            level: _engine.result,
            firstRun: widget.firstRun,
          ),
        ),
      );
      return;
    }
    setState(() {
      _question = _engine.next();
      _selected = null;
    });
  }

  Future<void> _close() async {
    if (!widget.firstRun) {
      Navigator.of(context).pop();
      return;
    }
    final pickByHand = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Testten çıkılsın mı?'),
        content: const Text(
          'Hikayeleri seviyene göre hazırlamak için seviyeni bilmemiz gerekiyor. '
          'İstersen testi bırakıp seviyeni elle seçebilirsin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Elle seç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Teste devam'),
          ),
        ],
      ),
    );
    if (pickByHand != true || !mounted) return;
    final level = await showLevelPicker(context);
    if (level == null || !mounted) return;
    await completeLevelFlow(context,
        level: level, source: LevelSource.manual, firstRun: true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final number = _engine.answeredCount + 1;
    final total = _engine.maxQuestions;
    final q = _question.question;

    return PopScope(
      canPop: !widget.firstRun,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Kapat',
            icon: const Icon(Icons.close_rounded),
            onPressed: _close,
          ),
          title: Text('Soru $number / $total'),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: number / total,
                  minHeight: 6,
                  color: AppColors.purple,
                  backgroundColor: AppColors.divider,
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.cardHighlight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          q.type.label,
                          style: text.labelMedium
                              ?.copyWith(color: AppColors.purple),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (q.passage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(q.passage!,
                            style: AppTheme.storyText(fontSize: 17)),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      q.prompt,
                      style: q.type == QuestionType.grammar
                          ? AppTheme.storyText(fontSize: 22)
                          : text.titleMedium,
                    ),
                    const SizedBox(height: 24),
                    for (var i = 0; i < _question.options.length; i++)
                      _OptionTile(
                        label: _question.options[i],
                        selected: _selected == i,
                        onTap: () => setState(() => _selected = i),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => _submit(null),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary),
                      child: const Text('Bilmiyorum, geç'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed:
                          _selected == null ? null : () => _submit(_selected),
                      child: const Text('Devam'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: selected ? AppColors.cardHighlight : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.amber : AppColors.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ),
      ),
    );
  }
}
