import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database.dart';
import '../gemini/gemini_client.dart';
import '../progress/progress_math.dart';
import '../story/story_repository.dart' show dayKey;
import '../words/word_state.dart';
import '../services.dart';
import '../story/story.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'home_shell.dart' show shellTab;
import 'reading/open_story.dart';
import 'words_screen.dart' show wordsFilter;
import 'settings_screen.dart';

/// Home: next ready story, generation state and errors (PRD §7.1, §9).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<(StoryRow, Story)?> _next = _loadNext();
  late Future<_HomeStats> _stats = _loadStats();

  @override
  void initState() {
    super.initState();
    storyPool.addListener(_onPool);
    storyRepo.revision.addListener(_reload);
    // Also covers PRD §9 "first launch": right after the level test.
    storyPool.fill();
  }

  @override
  void dispose() {
    storyPool.removeListener(_onPool);
    storyRepo.revision.removeListener(_reload);
    super.dispose();
  }

  void _onPool() => setState(() {});

  Future<(StoryRow, Story)?> _loadNext() async {
    // Very first launch: something to read even before a key is entered.
    if (await storyRepo.countStories() == 0) await _addSample();
    return storyRepo.nextReady();
  }

  Future<void> _addSample() async {
    final json = await rootBundle.loadString('assets/stories/sample_story.json');
    await storyRepo.addStory(Story.fromJsonString(json));
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _next = storyRepo.nextReady();
      _stats = _loadStats();
    });
  }

  void _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Merhaba 👋'),
        actions: [
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: FutureBuilder<(StoryRow, Story)?>(
        future: _next,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return Center(
                child: CircularProgressIndicator(color: AppColors.amber));
          }
          final next = snap.data;
          final error = storyPool.lastError;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _StatsBuilder(
                future: _stats,
                builder: (st) => _StreakCard(stats: st),
              ),
              const SizedBox(height: 16),
              if (storyPool.generating) ...[
                const GeneratingStrip(),
                const SizedBox(height: 16),
              ],
              if (next != null) ...[
                _NextStoryCard(
                  story: next.$2,
                  onRead: () => openStory(context, next.$1),
                ),
                if (error != null && !storyPool.generating) ...[
                  const SizedBox(height: 12),
                  _ErrorNote(
                    kind: error,
                    hasStories: true,
                    onSettings: _openSettings,
                    onRetry: storyPool.fill,
                  ),
                ],
              ] else if (!storyPool.generating)
                _EmptyCard(
                  error: error,
                  onGenerate: storyPool.generateOne,
                  onSettings: _openSettings,
                  onAddSample: _addSample,
                ),
              const SizedBox(height: 16),
              _StatsBuilder(
                future: _stats,
                builder: (st) => Row(
                  children: [
                    Expanded(
                      child: _SmallCard(
                        icon: Icons.replay_rounded,
                        color: AppColors.review,
                        value: st.reviewWaiting,
                        label: 'tekrar bekleyen kelime',
                        onTap: () {
                          wordsFilter.value = WordState.review;
                          shellTab.value = 2;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SmallCard(
                        icon: Icons.cloud_off_rounded,
                        color: AppColors.amber,
                        value: st.ready,
                        label: 'çevrimdışı hazır hikaye',
                        onTap: () => shellTab.value = 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// "Hikaye üretiliyor…" strip (Home and Library).
class GeneratingStrip extends StatelessWidget {
  const GeneratingStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: AppColors.purple),
          ),
          const SizedBox(width: 12),
          Text('Hikaye üretiliyor…',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

/// PRD §9 texts.
String errorText(GeminiErrorKind kind, {required bool hasStories}) =>
    switch (kind) {
      GeminiErrorKind.noKey =>
        'Yeni hikaye üretmek için Ayarlar\'dan Gemini API anahtarını gir.',
      GeminiErrorKind.invalidKey =>
        'API anahtarı geçersiz. Ayarlar\'dan kontrol et.',
      GeminiErrorKind.quota =>
        'Bugünlük limit doldu, hazır hikayelerden devam edebilirsin.',
      GeminiErrorKind.network => hasStories
          ? 'Yeni hikaye için internet gerekiyor. Hazır hikayeler okunabilir.'
          : 'Okunacak hikaye kalmadı, internete bağlanınca yeni hikaye üretebilirsin.',
      GeminiErrorKind.server ||
      GeminiErrorKind.invalidOutput =>
        'Hikaye üretilemedi. Tekrar deneyebilirsin.',
    };

/// One short line on why generation failed, from the error detail, so a
/// failure on the phone can be told apart (busy server, short story, …).
/// Null when there is nothing useful to add.
String? errorReason(GeminiErrorKind kind, String detail) {
  final d = detail.trim();
  if (d.isEmpty) return null;
  final first = d.split('\n').first;
  final short = first.length > 90 ? '${first.substring(0, 90)}…' : first;
  final code = RegExp(r'^\d{3}').stringMatch(d);
  return switch (kind) {
    GeminiErrorKind.server when code != null && code.startsWith('5') =>
      'Neden: Google sunucusu şu an yoğun ($code). Biraz sonra tekrar dene.',
    GeminiErrorKind.server => 'Neden: Gemini hatası ($short)',
    GeminiErrorKind.invalidOutput when d.contains('too short') =>
      'Neden: Gemini hikayeyi çok kısa yazdı.',
    GeminiErrorKind.invalidOutput when d.contains('meaning') =>
      'Neden: Kelime anlamları eksik geldi.',
    GeminiErrorKind.invalidOutput => 'Neden: Gemini geçersiz cevap verdi ($short)',
    GeminiErrorKind.network when d == 'timeout' =>
      'Neden: Cevap çok uzun sürdü (zaman aşımı).',
    GeminiErrorKind.network => 'Neden: Bağlantı hatası ($short)',
    GeminiErrorKind.quota => 'Ayrıntı: $short',
    GeminiErrorKind.noKey || GeminiErrorKind.invalidKey => null,
  };
}

class _ErrorReason extends StatelessWidget {
  const _ErrorReason(this.reason);

  final String reason;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          reason,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.textMuted, fontSize: 12),
        ),
      );
}

class _ErrorNote extends StatelessWidget {
  const _ErrorNote({
    required this.kind,
    required this.hasStories,
    required this.onSettings,
    required this.onRetry,
  });

  final GeminiErrorKind kind;
  final bool hasStories;
  final VoidCallback onSettings;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final keyProblem =
        kind == GeminiErrorKind.noKey || kind == GeminiErrorKind.invalidKey;
    final canRetry =
        kind == GeminiErrorKind.server || kind == GeminiErrorKind.invalidOutput;
    return Row(
      children: [
        Icon(Icons.info_outline_rounded,
            size: 18, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(errorText(kind, hasStories: hasStories),
                  style:
                      text.bodySmall?.copyWith(color: AppColors.textSecondary)),
              if (errorReason(kind, storyPool.lastErrorDetail)
                  case final reason?)
                _ErrorReason(reason),
            ],
          ),
        ),
        if (keyProblem)
          TextButton(onPressed: onSettings, child: const Text('Ayarlar')),
        if (canRetry)
          TextButton(onPressed: onRetry, child: const Text('Tekrar dene')),
      ],
    );
  }
}

class _NextStoryCard extends StatelessWidget {
  const _NextStoryCard({required this.story, required this.onRead});

  final Story story;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      color: AppColors.cardHighlight,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${story.level} · ${story.genreLabel}',
                style: text.labelMedium?.copyWith(color: AppColors.amber)),
            const SizedBox(height: 8),
            Text(story.title,
                style: AppTheme.storyText(fontSize: 24)
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              '${story.readingMinutes} dk · ${story.newWordCount} yeni kelime',
              style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onRead,
                child: const Text('Okumaya başla'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.error,
    required this.onGenerate,
    required this.onSettings,
    required this.onAddSample,
  });

  final GeminiErrorKind? error;
  final VoidCallback onGenerate;
  final VoidCallback onSettings;
  final VoidCallback onAddSample;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final keyProblem =
        error == GeminiErrorKind.noKey || error == GeminiErrorKind.invalidKey;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Okunacak hikaye kalmadı', style: text.titleMedium),
            const SizedBox(height: 6),
            Text(
              error == null
                  ? 'Yeni bir hikaye üretebilirsin.'
                  : errorText(error!, hasStories: false),
              style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            if (error != null)
              if (errorReason(error!, storyPool.lastErrorDetail)
                  case final reason?)
                _ErrorReason(reason),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: keyProblem
                  ? FilledButton(
                      onPressed: onSettings,
                      child: const Text('Ayarlara git'),
                    )
                  : FilledButton(
                      onPressed: onGenerate,
                      child: Text(
                          error == null ? 'Hikaye üret' : 'Tekrar dene'),
                    ),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: onAddSample,
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary),
                child: const Text('Örnek hikayeyi oku'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Numbers for the streak card and the two small cards (PRD §7.1).
class _HomeStats {
  _HomeStats({
    required this.studied,
    required this.streaks,
    required this.reviewWaiting,
    required this.ready,
  });

  final Set<String> studied;
  final Streaks streaks;
  final int reviewWaiting;
  final int ready;
}

Future<_HomeStats> _loadStats() async {
  final studied = (await queries.readingDays()).keys.toSet();
  final words = await queries.words();
  return _HomeStats(
    studied: studied,
    streaks: computeStreaks(studied, DateTime.now()),
    reviewWaiting:
        words.where((e) => e.word.state == WordState.review.name).length,
    ready: await storyRepo.countReady(),
  );
}

/// Shows nothing until the stats are loaded (keeps the layout calm).
class _StatsBuilder extends StatelessWidget {
  const _StatsBuilder({required this.future, required this.builder});

  final Future<_HomeStats> future;
  final Widget Function(_HomeStats) builder;

  @override
  Widget build(BuildContext context) => FutureBuilder<_HomeStats>(
        future: future,
        builder: (context, snap) => snap.data == null
            ? const SizedBox.shrink()
            : builder(snap.data!),
      );
}

/// Current and longest streak, and this week's days: filled = studied,
/// outlined = today (PRD §7.1).
class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.stats});

  final _HomeStats stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = weekStart(today);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.local_fire_department_rounded,
                    color: AppColors.amber, size: 28),
                const SizedBox(width: 8),
                Text('${stats.streaks.current}',
                    style: text.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 6),
                Text('günlük seri', style: text.bodyMedium),
                const Spacer(),
                Text('En uzun: ${stats.streaks.longest}',
                    style: text.bodySmall
                        ?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 7; i++)
                  _WeekDay(
                    label: trWeekdaysShort[i],
                    day: DateTime(monday.year, monday.month, monday.day + i),
                    today: today,
                    studied: stats.studied,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.label,
    required this.day,
    required this.today,
    required this.studied,
  });

  final String label;
  final DateTime day;
  final DateTime today;
  final Set<String> studied;

  @override
  Widget build(BuildContext context) {
    final done = studied.contains(dayKey(day));
    final isToday = day == today;
    return Column(
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: AppColors.textMuted)),
        const SizedBox(height: 6),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? AppColors.amber : AppColors.cardHighlight,
            border: isToday
                ? Border.all(color: AppColors.amber, width: 2)
                : null,
          ),
          child: done
              ? const Icon(Icons.check_rounded,
                  size: 16, color: AppColors.onAmber)
              : null,
        ),
      ],
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 8),
              Text('$value',
                  style:
                      text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              Text(label,
                  style: text.bodySmall
                      ?.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
