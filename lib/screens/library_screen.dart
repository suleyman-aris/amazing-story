import 'package:flutter/material.dart';

import '../data/database.dart';
import '../gemini/gemini_client.dart';
import '../progress/progress_math.dart' show formatDate;
import '../services.dart';
import '../story/story.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/speak_button.dart';
import 'home_screen.dart' show GeneratingStrip, errorReason, errorText;
import 'reading/open_story.dart';

/// Kütüphane (PRD §7.4): ready stories and stories already read.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late Future<({List<StoryRow> ready, List<StoryRow> read})> _stories =
      queries.stories();

  @override
  void initState() {
    super.initState();
    storyRepo.revision.addListener(_reload);
    storyPool.addListener(_onPool);
  }

  @override
  void dispose() {
    storyRepo.revision.removeListener(_reload);
    storyPool.removeListener(_onPool);
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _stories = queries.stories();
    });
  }

  void _onPool() {
    if (mounted) setState(() {});
  }

  Future<void> _generate() async {
    if (storyPool.generating) return;
    await storyPool.generateOne();
    final error = storyPool.lastError;
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: AppColors.cardHighlight,
        content: Text(
          [
            error == GeminiErrorKind.network
                ? 'İnternet gerekiyor.'
                : errorText(error, hasStories: true),
            ?errorReason(error, storyPool.lastErrorDetail),
          ].join('\n'),
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Kütüphane')),
      body: FutureBuilder(
        future: _stories,
        builder: (context, snap) {
          final data = snap.data;
          if (data == null) {
            return Center(
                child: CircularProgressIndicator(color: AppColors.amber));
          }
          final total = data.ready.length + data.read.length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('$total hikaye',
                        style: text.bodyMedium
                            ?.copyWith(color: AppColors.textSecondary)),
                  ),
                  FilledButton.icon(
                    onPressed: storyPool.generating ? null : _generate,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text('Yeni hikaye üret'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (storyPool.generating) ...[
                const GeneratingStrip(),
                const SizedBox(height: 16),
              ],
              _SectionTitle('Hazır, okunmayı bekliyor', data.ready.length),
              if (data.ready.isEmpty)
                _Note('Hazır hikaye yok.')
              else
                for (final row in data.ready)
                  _StoryTile(row: row, onTap: () => openStory(context, row)),
              const SizedBox(height: 20),
              _SectionTitle('Okunanlar', data.read.length),
              if (data.read.isEmpty)
                _Note('Henüz bitirdiğin hikaye yok.')
              else
                for (final row in data.read)
                  _StoryTile(row: row, onTap: () => openStory(context, row)),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.count);

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text('$title · $count',
            style: Theme.of(context).textTheme.titleSmall),
      );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textMuted)),
      );
}

/// Row: serif title, level badge, genre and length; read rows also
/// show the date and a speaker to listen again (PRD §7.4).
class _StoryTile extends StatelessWidget {
  const _StoryTile({required this.row, required this.onTap});

  final StoryRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final story = Story.fromJsonString(row.json);
    final read = row.status == 'read';
    final finished = row.finishedAt;
    final meta = [
      story.genreLabel,
      '${story.readingMinutes} dk',
      if (read && finished != null) formatDate(finished.toLocal()),
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(story.title,
                        style: AppTheme.storyText(fontSize: 18)
                            .copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _LevelBadge(story.level),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(meta,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall
                                  ?.copyWith(color: AppColors.textSecondary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (read)
                SpeakButton(
                  text: story.plainText,
                  id: 'library:${row.id}',
                  tooltip: 'Hikayeyi dinle',
                )
              else
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Tooltip(
                    message: 'Çevrimdışı hazır',
                    child: Icon(Icons.cloud_off_rounded,
                        size: 20, color: AppColors.textMuted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge(this.level);

  final String level;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.cardHighlight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(level,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: AppColors.amber)),
      );
}
