import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../level/level_feedback.dart';
import '../../services.dart';
import '../../story/story.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/speak_button.dart';
import 'sentence_panel.dart';
import 'word_popup.dart';

/// What the reading screen returns when the user taps "Bitirdim".
/// The word lifecycle (step 4) consumes this; nothing is saved before
/// the story is finished (PRD §5).
class ReadingResult {
  ReadingResult({
    required this.clickedForms,
    required this.feedback,
    required this.readSeconds,
  });

  /// lemma -> surface forms the user tapped in this story.
  final Map<String, Set<String>> clickedForms;
  final ReadingFeedback? feedback;
  final int readSeconds;
}

/// Story reading screen (PRD §7.2). Pushed on top of the shell, so the
/// bottom navigation bar is hidden here.
class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key, required this.story, this.reread = false});

  final Story story;

  /// Opened from Library's "Okunanlar": nothing is saved, the bottom
  /// bar only has "Kapat" (word counters move once per story, PRD §5).
  final bool reread;

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  final _stopwatch = Stopwatch()..start();

  /// Recognizer per tappable token, keyed by (paragraph, token).
  final _recognizers = <(int, int), TapGestureRecognizer>{};
  final _clicked = <String, Set<String>>{};
  (int, int)? _selected;
  ReadingFeedback? _feedback;

  /// Long-pressed sentence: (paragraph, sentence index), or null.
  (int, int)? _sentence;

  /// Sentences that have a translation, in reading order (for ‹ ›).
  late final List<(int, int)> _translated = [
    for (var p = 0; p < _story.paragraphs.length; p++)
      for (var s = 0; s < _story.sentenceRanges(p).length; s++)
        if (_story.translationOf(p, s) != null) (p, s),
  ];

  final _scroll = ScrollController();
  final _panelKey = GlobalKey();
  late final List<GlobalKey> _paragraphKeys = [
    for (final _ in _story.paragraphs) GlobalKey(),
  ];

  /// Character offset of every token in its paragraph's text.
  final _tokenStarts = <int, List<int>>{};

  /// "Uzun bas" tip, shown until the first long press.
  bool _showTip = false;
  static const _tipSetting = 'sentence_tip_seen';

  Story get _story => widget.story;

  @override
  void initState() {
    super.initState();
    for (var p = 0; p < _story.paragraphs.length; p++) {
      final tokens = _story.paragraphs[p];
      for (var t = 0; t < tokens.length; t++) {
        if (!tokens[t].isTappable) continue;
        _recognizers[(p, t)] = TapGestureRecognizer()
          ..onTap = () => _onWordTap(p, t);
      }
    }
    if (_story.hasTranslations) {
      db.getSetting(_tipSetting).then((v) {
        if (mounted && v == null) setState(() => _showTip = true);
      });
    }
  }

  @override
  void dispose() {
    for (final r in _recognizers.values) {
      r.dispose();
    }
    _scroll.dispose();
    tts.stop();
    super.dispose();
  }

  Future<void> _onWordTap(int p, int t) async {
    final token = _story.paragraphs[p][t];
    setState(() {
      _selected = (p, t);
      _clicked
          .putIfAbsent(token.lemma!, () => {})
          .add(token.surface.toLowerCase());
    });
    final (sentence, index) = _story.sentenceAt(p, t);
    await showWordPopup(
      context,
      token: token,
      sentence: sentence,
      highlightIndex: index,
      addedToList: !widget.reread,
    );
    if (mounted) setState(() => _selected = null);
  }

  /// Long press on a paragraph: open the sentence under the finger.
  void _onLongPress(int p, LongPressStartDetails d) {
    final box = _paragraphKeys[p].currentContext?.findRenderObject();
    final starts = _tokenStarts[p];
    if (box is! RenderParagraph || starts == null) return;
    final offset =
        box.getPositionForOffset(box.globalToLocal(d.globalPosition)).offset;
    var t = 0;
    while (t + 1 < starts.length && starts[t + 1] <= offset) {
      t++;
    }
    final s = _story.sentenceIndexOf(p, t);
    if (_story.translationOf(p, s) == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          backgroundColor: AppColors.cardHighlight,
          content: Text(
            _story.hasTranslations
                ? 'Bu cümlenin çevirisi yok.'
                : 'Bu hikayede cümle çevirisi yok. Yeni üretilen '
                    'hikayelerde var.',
            style: TextStyle(color: AppColors.textPrimary),
          ),
        ));
      return;
    }
    HapticFeedback.selectionClick();
    if (_showTip) {
      _showTip = false;
      db.setSetting(_tipSetting, '1');
    }
    _openSentence((p, s));
  }

  void _openSentence((int, int) k) {
    setState(() => _sentence = k);
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealSentence());
  }

  void _stepSentence(int delta) {
    final i = _translated.indexOf(_sentence!) + delta;
    if (i >= 0 && i < _translated.length) _openSentence(_translated[i]);
  }

  /// Scrolls so the open sentence sits between the app bar and the panel.
  void _revealSentence() {
    final k = _sentence;
    if (k == null || !_scroll.hasClients) return;
    final box = _paragraphKeys[k.$1].currentContext?.findRenderObject();
    final panel = _panelKey.currentContext?.findRenderObject();
    final starts = _tokenStarts[k.$1];
    if (box is! RenderParagraph || panel is! RenderBox || starts == null) {
      return;
    }
    final (a, b) = _story.sentenceRanges(k.$1)[k.$2];
    final rects = box.getBoxesForSelection(TextSelection(
      baseOffset: starts[a],
      extentOffset: starts[b] + _story.paragraphs[k.$1][b].surface.length,
    ));
    if (rects.isEmpty) return;
    final top = box.localToGlobal(Offset(0, rects.first.top)).dy;
    final bottom = box.localToGlobal(Offset(0, rects.last.bottom)).dy;
    final panelTop = panel.localToGlobal(Offset.zero).dy;
    final barBottom = MediaQuery.of(context).padding.top + kToolbarHeight;
    var delta = 0.0;
    if (bottom > panelTop - 16) delta = bottom - (panelTop - 16);
    if (top - delta < barBottom + 16) delta = top - (barBottom + 16);
    if (delta.abs() < 1) return;
    final pos = _scroll.position;
    _scroll.animateTo(
      (pos.pixels + delta).clamp(pos.minScrollExtent, pos.maxScrollExtent),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _toggleFeedback(ReadingFeedback f) =>
      setState(() => _feedback = _feedback == f ? null : f);

  void _finish() {
    _stopwatch.stop();
    Navigator.of(context).pop(
      ReadingResult(
        clickedForms: _clicked,
        feedback: _feedback,
        readSeconds: _stopwatch.elapsed.inSeconds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final newCount = _story.newWordCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${_story.level} · ${_story.genreLabel}',
          style: text.titleSmall?.copyWith(color: AppColors.textSecondary),
        ),
        centerTitle: true,
        actions: [
          SpeakButton(
            text: _story.plainText,
            id: 'story',
            tooltip: 'Hikayeyi dinle',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        controller: _scroll,
        // Room to scroll the last sentences above the open panel.
        padding: EdgeInsets.fromLTRB(24, 8, 24,
            _sentence == null ? 32 : MediaQuery.of(context).size.height * 0.5),
        children: [
          Text(
            _story.title,
            style: AppTheme.storyText(
              fontSize: 28,
            ).copyWith(fontWeight: FontWeight.w600, height: 1.3),
          ),
          const SizedBox(height: 8),
          Text(
            '${_story.readingMinutes} dk okuma'
            '${newCount > 0 ? ' · $newCount yeni kelime' : ''}',
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          if (_showTip) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.touch_app_outlined,
                    size: 16, color: AppColors.purple),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Anlamadığın bir cümleye uzun bas, Türkçesi açılır.',
                    style: text.bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          for (var p = 0; p < _story.paragraphs.length; p++)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              // Short tap: word popup (span recognizers). Long press:
              // the whole sentence's translation.
              child: GestureDetector(
                onLongPressStart: (d) => _onLongPress(p, d),
                child: RichText(
                  key: _paragraphKeys[p],
                  textScaler: MediaQuery.textScalerOf(context),
                  text: TextSpan(children: _paragraphSpans(p)),
                ),
              ),
            ),
        ],
      ),
      bottomSheet: _sentenceSheet(),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: widget.reread
              ? FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kapat'),
                )
              : Row(
                  children: [
                    Expanded(
                      child: _FeedbackButton(
                        label: 'Çok kolay',
                        selected: _feedback == ReadingFeedback.tooEasy,
                        onPressed: () =>
                            _toggleFeedback(ReadingFeedback.tooEasy),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _finish,
                        child: const Text('Bitirdim'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FeedbackButton(
                        label: 'Çok zor',
                        selected: _feedback == ReadingFeedback.tooHard,
                        onPressed: () =>
                            _toggleFeedback(ReadingFeedback.tooHard),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget? _sentenceSheet() {
    final k = _sentence;
    if (k == null) return null;
    final (a, b) = _story.sentenceRanges(k.$1)[k.$2];
    return SentencePanel(
      key: _panelKey,
      english: Story.joinTokens(_story.paragraphs[k.$1].sublist(a, b + 1)),
      translation: _story.translationOf(k.$1, k.$2)!,
      index: _translated.indexOf(k),
      count: _translated.length,
      onPrev: () => _stepSentence(-1),
      onNext: () => _stepSentence(1),
      onClose: () => setState(() => _sentence = null),
    );
  }

  List<InlineSpan> _paragraphSpans(int p) {
    final base = AppTheme.storyText();
    final tokens = _story.paragraphs[p];
    final spans = <InlineSpan>[];
    final starts = <int>[];
    var length = 0;
    (int, int)? open;
    if (_sentence?.$1 == p) open = _story.sentenceRanges(p)[_sentence!.$2];
    StoryToken? prev;
    for (var t = 0; t < tokens.length; t++) {
      final token = tokens[t];
      final inOpen = open != null && t >= open.$1 && t <= open.$2;
      final sentenceStyle = inOpen
          ? base.copyWith(
              background: Paint()
                ..color = AppColors.purple.withValues(alpha: 0.22))
          : base;
      if (Story.needsSpaceBefore(prev, token)) {
        // The space between two words of the open sentence is marked too.
        final inside = open != null && t > open.$1 && t <= open.$2;
        spans.add(TextSpan(text: ' ', style: inside ? sentenceStyle : base));
        length += 1;
      }
      prev = token;
      starts.add(length);
      length += token.surface.length;

      final selected = _selected == (p, t);
      var style = sentenceStyle;
      if (selected) {
        style = base.copyWith(
          color: AppColors.onAmber,
          background: Paint()..color = AppColors.amber,
        );
      } else if (token.isTarget) {
        style = sentenceStyle.copyWith(
          decoration: TextDecoration.underline,
          decorationColor: AppColors.amber.withValues(alpha: 0.6),
          decorationThickness: 1.6,
        );
      }
      spans.add(
        TextSpan(
          text: token.surface,
          style: style,
          recognizer: _recognizers[(p, t)],
        ),
      );
    }
    _tokenStarts[p] = starts;
    return spans;
  }
}

class _FeedbackButton extends StatelessWidget {
  const _FeedbackButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        backgroundColor: selected ? AppColors.cardHighlight : null,
        foregroundColor: selected ? AppColors.purple : AppColors.textSecondary,
        side: BorderSide(
          color: selected ? AppColors.purple : AppColors.divider,
        ),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
