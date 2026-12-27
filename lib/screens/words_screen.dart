import 'package:flutter/material.dart';

import '../data/app_queries.dart';
import '../services.dart';
import '../theme/app_colors.dart';
import '../widgets/speak_button.dart';
import '../words/word_state.dart';
import 'reading/word_popup.dart' show sentenceSpan;

/// Selected state filter; Home sets it to Review before switching here.
final wordsFilter = ValueNotifier<WordState?>(null);

/// Kelimelerim (PRD §7.5): every word tapped in a finished story.
class WordsScreen extends StatefulWidget {
  const WordsScreen({super.key});

  @override
  State<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends State<WordsScreen> {
  late Future<List<WordEntry>> _words = queries.words();
  String _query = '';
  String? _open;

  @override
  void initState() {
    super.initState();
    storyRepo.revision.addListener(_reload);
    wordsFilter.addListener(_onFilter);
  }

  void _onFilter() {
    if (mounted) setState(() {});
  }

  WordState? get _filter => wordsFilter.value;

  @override
  void dispose() {
    storyRepo.revision.removeListener(_reload);
    wordsFilter.removeListener(_onFilter);
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _words = queries.words();
    });
  }

  bool _matches(WordEntry e) {
    if (_filter != null && WordState.fromName(e.word.state) != _filter) {
      return false;
    }
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return e.word.lemma.toLowerCase().contains(q) ||
        e.word.trLemma.toLowerCase().contains(q) ||
        e.forms.any((f) => f.contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Kelimelerim')),
      body: FutureBuilder<List<WordEntry>>(
        future: _words,
        builder: (context, snap) {
          final all = snap.data;
          if (all == null) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            );
          }
          if (all.isEmpty) return const _EmptyWords();
          final shown = all.where(_matches).toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  '${all.length} kelime',
                  style: text.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Kelime ara',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _chip('Tümü', null, all.length, null),
                    for (final s in WordState.values)
                      _chip(
                        s.label,
                        s,
                        all
                            .where((e) => WordState.fromName(e.word.state) == s)
                            .length,
                        s.color,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Eşleşen kelime yok.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              for (final e in shown)
                _WordTile(
                  entry: e,
                  open: _open == e.word.lemma,
                  onTap: () => setState(
                    () => _open = _open == e.word.lemma ? null : e.word.lemma,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, WordState? state, int count, Color? dot) {
    final selected = _filter == state;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: selected,
        onSelected: (_) => wordsFilter.value = state,
        showCheckmark: false,
        selectedColor: AppColors.cardHighlight,
        backgroundColor: AppColors.card,
        side: BorderSide(color: selected ? AppColors.amber : AppColors.divider),
        avatar: dot == null
            ? null
            : CircleAvatar(radius: 5, backgroundColor: dot),
        label: Text('$label $count'),
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.entry,
    required this.open,
    required this.onTap,
  });

  final WordEntry entry;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final word = entry.word;
    final state = WordState.fromName(word.state);
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: state.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(word.lemma, style: text.titleMedium),
                      if (word.trLemma.isNotEmpty)
                        Text(
                          word.trLemma,
                          style: text.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                SpeakButton(text: word.lemma, id: 'word:${word.lemma}'),
                Icon(
                  open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
        if (open) _WordDetails(entry: entry),
        const Divider(height: 1, indent: 20, endIndent: 20),
      ],
    );
  }
}

/// Opened row: example sentence, seen forms, story count (PRD §7.5).
class _WordDetails extends StatefulWidget {
  const _WordDetails({required this.entry});

  final WordEntry entry;

  @override
  State<_WordDetails> createState() => _WordDetailsState();
}

class _WordDetailsState extends State<_WordDetails> {
  late final Future<WordExample?> _example = queries.exampleFor(
    widget.entry.word.lemma,
  );

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final text = Theme.of(context).textTheme;
    final label = text.labelSmall?.copyWith(
      color: AppColors.textMuted,
      letterSpacing: 1,
    );
    final state = WordState.fromName(entry.word.state);
    return Padding(
      padding: const EdgeInsets.fromLTRB(44, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<WordExample?>(
            future: _example,
            builder: (context, snap) {
              final ex = snap.data;
              if (ex == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ÖRNEK CÜMLE', style: label),
                    const SizedBox(height: 4),
                    Text.rich(sentenceSpan(ex.tokens, ex.index)),
                    const SizedBox(height: 2),
                    Text(
                      '“${ex.storyTitle}”',
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (entry.forms.isNotEmpty) ...[
            Text('GÖRÜLEN BİÇİMLER', style: label),
            const SizedBox(height: 4),
            Text(entry.forms.join(', '), style: text.bodyMedium),
            const SizedBox(height: 12),
          ],
          Text(
            '${entry.storyCount} hikayede çıktı · '
            '${entry.word.clickCount} kez baktın · ${state.label}',
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _EmptyWords extends StatelessWidget {
  const _EmptyWords();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.translate_rounded,
              size: 56,
              color: AppColors.purple,
            ),
            const SizedBox(height: 16),
            Text(
              'Henüz kelime yok.\nHikayede bir kelimeye dokunup '
              '"Bitirdim"e bastığında burada görünür.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
