import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../progress/progress_math.dart' show formatDuration;
import '../../services.dart';
import '../../story/story.dart';
import '../../story/story_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../words/word_state.dart';

/// What the user picked on the summary screen.
enum SummaryAction { nextStory, home }

/// Hikaye sonu özeti (PRD §7.3).
class StorySummaryScreen extends StatelessWidget {
  const StorySummaryScreen({
    super.key,
    required this.story,
    required this.summary,
    required this.readSeconds,
    required this.streak,
    required this.hasNext,
  });

  final Story story;
  final FinishSummary summary;
  final int readSeconds;

  /// Current streak in days, after this story.
  final int streak;

  /// A ready story is waiting, so "Sıradaki hikaye" can open it.
  final bool hasNext;

  /// Why a word now counts as learned (PRD §5 rules).
  String get _reason =>
      'Üst üste ${storyRepo.lifecycle.learnAfter} hikayede bakmadan okudun';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final clicked = [...summary.clicked]
      ..sort((a, b) => a.lemma.compareTo(b.lemma));
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Center(
              child: CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.learned,
                child: Icon(Icons.check_rounded,
                    size: 38, color: AppColors.onAmber),
              ),
            ),
            const SizedBox(height: 16),
            Text('Hikaye tamamlandı',
                textAlign: TextAlign.center, style: text.titleMedium),
            const SizedBox(height: 6),
            Text(story.title,
                textAlign: TextAlign.center,
                style: AppTheme.storyText(fontSize: 24)
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(formatDuration(readSeconds),
                textAlign: TextAlign.center,
                style:
                    text.bodySmall?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.cardHighlight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department_rounded,
                        color: AppColors.amber, size: 20),
                    const SizedBox(width: 6),
                    Text('$streak günlük seri', style: text.titleSmall),
                  ],
                ),
              ),
            ),
            if (summary.newLevel != null) ...[
              const SizedBox(height: 12),
              Text(
                'Geri bildirimlerine göre seviyen ${summary.newLevel!.code} oldu.',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.amber),
              ),
            ],
            const SizedBox(height: 28),
            Text('Baktığın kelimeler · ${clicked.length}',
                style: text.titleSmall),
            const SizedBox(height: 8),
            if (clicked.isEmpty)
              Text('Bu hikayede hiçbir kelimeye bakmadın.',
                  style: text.bodySmall?.copyWith(color: AppColors.textMuted))
            else
              for (final w in clicked) _WordRow(word: w),
            if (summary.newlyLearned.isNotEmpty) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.learned.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.learned.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Artık öğrenildi sayılıyor',
                        style: text.titleSmall
                            ?.copyWith(color: AppColors.learned)),
                    const SizedBox(height: 8),
                    for (final w in summary.newlyLearned)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.trLemma.isEmpty
                                  ? w.lemma
                                  : '${w.lemma} · ${w.trLemma}',
                              style: text.bodyLarge,
                            ),
                            Text(_reason,
                                style: text.bodySmall?.copyWith(
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: hasNext
                    ? () => Navigator.of(context).pop(SummaryAction.nextStory)
                    : null,
                child: Text(hasNext ? 'Sıradaki hikaye' : 'Hazır hikaye yok'),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(SummaryAction.home),
                child: const Text('Ana sayfaya dön'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Root, state dot and meaning.
class _WordRow extends StatelessWidget {
  const _WordRow({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = WordState.fromName(word.state);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Tooltip(
            message: state.label,
            child: Container(
              width: 10,
              height: 10,
              decoration:
                  BoxDecoration(color: state.color, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 12),
          Text(word.lemma, style: text.bodyLarge),
          const SizedBox(width: 8),
          Expanded(
            child: Text(word.trLemma,
                overflow: TextOverflow.ellipsis,
                style:
                    text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
