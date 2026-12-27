import 'package:flutter/material.dart';

import '../../story/story.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/speak_button.dart';

/// Bottom panel of the reading screen for a long-pressed sentence: the
/// whole Turkish translation, the sentence in meaning chunks
/// (English → Turkish), a speaker, and ‹ › to move between sentences.
class SentencePanel extends StatelessWidget {
  const SentencePanel({
    super.key,
    required this.english,
    required this.translation,
    required this.index,
    required this.count,
    required this.onPrev,
    required this.onNext,
    required this.onClose,
  });

  /// The sentence as it appears in the story.
  final String english;
  final SentenceTranslation translation;
  final int index;
  final int count;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.55,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Önceki cümle',
                    onPressed: index > 0 ? onPrev : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text(
                    'Cümle ${index + 1} / $count',
                    style: text.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sonraki cümle',
                    onPressed: index < count - 1 ? onNext : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                  const Spacer(),
                  SpeakButton(
                    text: english,
                    id: 'sentence-$index',
                    tooltip: 'Cümleyi dinle',
                  ),
                  IconButton(
                    tooltip: 'Kapat',
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  Text(
                    'TÜRKÇESİ',
                    style: text.labelSmall?.copyWith(
                      color: AppColors.amber,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    translation.tr,
                    style: text.titleMedium?.copyWith(height: 1.45),
                  ),
                  if (translation.chunks.length > 1) ...[
                    const SizedBox(height: 18),
                    Text(
                      'PARÇA PARÇA',
                      style: text.labelSmall?.copyWith(
                        color: AppColors.amber,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final (en, tr) in translation.chunks)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                en,
                                style: AppTheme.storyText(
                                  fontSize: 15,
                                ).copyWith(height: 1.4),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                tr,
                                style: text.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
