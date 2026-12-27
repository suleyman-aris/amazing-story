import 'dart:ui';

import 'package:flutter/material.dart';

import '../../story/story.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/speak_button.dart';

/// Word popup (PRD §7.2): glass bottom sheet with the word, pronunciation,
/// part of speech, speaker, meaning in this story, example sentence,
/// "Listene eklendi" and — for inflected words — the root form row.
Future<void> showWordPopup(
  BuildContext context, {
  required StoryToken token,
  required List<StoryToken> sentence,
  required int highlightIndex,
  bool addedToList = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black26,
    isScrollControlled: true,
    elevation: 0,
    builder: (_) => WordPopup(
      token: token,
      sentence: sentence,
      highlightIndex: highlightIndex,
      addedToList: addedToList,
    ),
  );
}

const _posLabels = {
  'noun': 'isim',
  'verb': 'fiil',
  'adjective': 'sıfat',
  'adverb': 'zarf',
  'preposition': 'edat',
  'pronoun': 'zamir',
  'conjunction': 'bağlaç',
  'phrasal verb': 'öbek fiil',
};

const _formLabels = {
  'past tense': 'geçmiş zaman',
  'past participle': '3. hal (past participle)',
  '-ing form': '-ing hali',
  'plural': 'çoğul',
  'comparative': 'karşılaştırma (-er)',
  'superlative': 'üstünlük (-est)',
  'third person': '3. tekil şahıs (-s)',
};

class WordPopup extends StatelessWidget {
  const WordPopup({
    super.key,
    required this.token,
    required this.sentence,
    required this.highlightIndex,
    this.addedToList = true,
  });

  final StoryToken token;
  final List<StoryToken> sentence;
  final int highlightIndex;

  /// False when re-reading a finished story: taps are not saved then.
  final bool addedToList;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pos = _posLabels[token.pos] ?? token.pos;
    final ipa = token.ipa;
    final subtitle = [if (ipa != null) '/$ipa/', ?pos].join(' · ');

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.78),
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          token.surface,
                          style: text.headlineMedium?.copyWith(
                            color: AppColors.amber,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SpeakButton(text: token.surface, size: 28),
                    ],
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 18),
                  _Label('Bu hikayede'),
                  const SizedBox(height: 4),
                  Text(
                    token.trInContext ?? token.trLemma ?? '-',
                    style: text.titleLarge,
                  ),
                  if (token.isInflected) ...[
                    const SizedBox(height: 16),
                    _RootRow(token: token),
                  ],
                  const SizedBox(height: 16),
                  _Label('Örnek cümle'),
                  const SizedBox(height: 4),
                  Text.rich(_sentenceSpan()),
                  if (addedToList) ...[
                    const SizedBox(height: 18),
                    const _AddedChip(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextSpan _sentenceSpan() => sentenceSpan(sentence, highlightIndex);
}

/// Example sentence with the word at [highlightIndex] in amber.
/// Also used by Kelimelerim.
TextSpan sentenceSpan(List<StoryToken> sentence, int highlightIndex) {
  final base = AppTheme.storyText(
    fontSize: 16,
  ).copyWith(color: AppColors.textSecondary, height: 1.5);
  final spans = <InlineSpan>[];
  StoryToken? prev;
  for (var i = 0; i < sentence.length; i++) {
    final t = sentence[i];
    if (Story.needsSpaceBefore(prev, t)) spans.add(const TextSpan(text: ' '));
    prev = t;
    spans.add(
      TextSpan(
        text: t.surface,
        style: i == highlightIndex
            ? TextStyle(
                color: AppColors.amber,
                fontWeight: FontWeight.w600,
              )
            : null,
      ),
    );
  }
  return TextSpan(style: base, children: spans);
}

/// "Kök hali" row: root word, inflection, meaning and its own speaker.
class _RootRow extends StatelessWidget {
  const _RootRow({required this.token});

  final StoryToken token;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final form = _formLabels[token.form] ?? token.form;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
      decoration: BoxDecoration(
        color: AppColors.cardHighlight.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kök hali${form != null ? ' · $form' : ''}',
                  style: text.labelSmall?.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: token.lemma,
                        style: text.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (token.trLemma != null)
                        TextSpan(
                          text: '  ${token.trLemma}',
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SpeakButton(text: token.lemma!),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: AppColors.textMuted,
      letterSpacing: 1.1,
    ),
  );
}

class _AddedChip extends StatelessWidget {
  const _AddedChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.learning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 16, color: AppColors.learning),
          const SizedBox(width: 6),
          Text(
            'Listene eklendi',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.learning),
          ),
        ],
      ),
    );
  }
}
