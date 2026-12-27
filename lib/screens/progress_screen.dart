import 'package:flutter/material.dart';

import '../data/database.dart';
import '../progress/progress_math.dart';
import '../services.dart';
import '../story/story_repository.dart' show dayKey;
import '../theme/app_colors.dart';
import '../words/word_state.dart';

/// Everything İlerleme shows, loaded at once from the local DB.
class _ProgressData {
  _ProgressData({
    required this.days,
    required this.stateCounts,
    required this.weekly,
    required this.totals,
    required this.levels,
  });

  final Map<String, ReadingDay> days;
  final Map<WordState, int> stateCounts;
  final List<({DateTime start, int count})> weekly;
  final ({int stories, int seconds}) totals;
  final List<LevelHistoryData> levels;
}

Future<_ProgressData> _load() async {
  final days = await queries.readingDays();
  final words = await queries.words();
  final now = DateTime.now();
  return _ProgressData(
    days: days,
    stateCounts: {
      for (final s in WordState.values)
        s: words.where((e) => WordState.fromName(e.word.state) == s).length,
    },
    weekly: weeklyLearned(
      [
        for (final e in words)
          if (e.word.learnedAt != null) e.word.learnedAt!.toLocal(),
      ],
      now,
    ),
    totals: await queries.readingTotals(),
    levels: await queries.levelHistory(),
  );
}

/// İlerleme (PRD §7.6): streaks, monthly calendar, word distribution,
/// weekly learned words, totals and level history. Scrollable.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late Future<_ProgressData> _data = _load();

  @override
  void initState() {
    super.initState();
    storyRepo.revision.addListener(_reload);
  }

  @override
  void dispose() {
    storyRepo.revision.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _data = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İlerleme')),
      body: FutureBuilder<_ProgressData>(
        future: _data,
        builder: (context, snap) {
          final d = snap.data;
          if (d == null) {
            return Center(
                child: CircularProgressIndicator(color: AppColors.amber));
          }
          final streaks = computeStreaks(d.days.keys.toSet(), DateTime.now());
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _BigNumber(
                      value: '${streaks.current}',
                      label: 'Mevcut seri (gün)',
                      icon: Icons.local_fire_department_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BigNumber(
                      value: '${streaks.longest}',
                      label: 'En uzun seri (gün)',
                      icon: Icons.emoji_events_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Section(child: _Calendar(days: d.days)),
              const SizedBox(height: 16),
              _Section(
                title: 'Kelime dağılımı',
                child: _StateBar(counts: d.stateCounts),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Haftalık öğrenilen kelime',
                child: _WeeklyChart(weeks: d.weekly),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _BigNumber(
                      value: '${d.totals.stories}',
                      label: 'Okunan hikaye',
                      icon: Icons.menu_book_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BigNumber(
                      value: formatDuration(d.totals.seconds),
                      label: 'Toplam okuma',
                      icon: Icons.schedule_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Seviye geçmişi',
                child: _LevelHistory(rows: d.levels),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Text(title!, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 14),
              ],
              child,
            ],
          ),
        ),
      );
}

class _BigNumber extends StatelessWidget {
  const _BigNumber({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.amber, size: 22),
            const SizedBox(height: 8),
            Text(value,
                style: text.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            Text(label,
                style:
                    text.bodySmall?.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// Monthly calendar with arrows (PRD §7.6). Filled amber = studied,
/// outlined = today, empty = not studied. Tap a day for its numbers.
class _Calendar extends StatefulWidget {
  const _Calendar({required this.days});

  final Map<String, ReadingDay> days;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _picked;

  void _shift(int delta) => setState(() {
        _month = DateTime(_month.year, _month.month + delta);
        _picked = null;
      });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isCurrentMonth =
        _month.year == today.year && _month.month == today.month;
    final cells = monthGrid(_month.year, _month.month);
    final picked = _picked;
    final pickedDay = picked == null ? null : widget.days[dayKey(picked)];

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Önceki ay',
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => _shift(-1),
            ),
            Expanded(
              child: Text(
                '${trMonths[_month.month - 1]} ${_month.year}',
                textAlign: TextAlign.center,
                style: text.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Sonraki ay',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: isCurrentMonth ? null : () => _shift(1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final w in trWeekdaysShort)
              Expanded(
                child: Text(w,
                    textAlign: TextAlign.center,
                    style: text.labelSmall
                        ?.copyWith(color: AppColors.textMuted)),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var r = 0; r < cells.length ~/ 7; r++)
          Row(
            children: [
              for (final day in cells.sublist(r * 7, r * 7 + 7))
                Expanded(
                  child: day == null
                      ? const SizedBox(height: 40)
                      : _DayCell(
                          day: day,
                          studied: widget.days.containsKey(dayKey(day)),
                          isToday: day == today,
                          selected: day == picked,
                          onTap: () => setState(
                              () => _picked = day == picked ? null : day),
                        ),
                ),
            ],
          ),
        const SizedBox(height: 10),
        AnimatedSize(
          duration: const Duration(milliseconds: 150),
          child: picked == null
              ? const SizedBox(width: double.infinity)
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardHighlight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    pickedDay == null
                        ? '${formatDate(picked)}: çalışılmadı'
                        : '${formatDate(picked)}: '
                            '${pickedDay.storiesFinished} hikaye · '
                            '${pickedDay.wordsClicked} kelimeye bakıldı',
                    style: text.bodyMedium,
                  ),
                ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.studied,
    required this.isToday,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final bool studied;
  final bool isToday;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return InkResponse(
      onTap: onTap,
      radius: 22,
      child: SizedBox(
        height: 40,
        child: Center(
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: studied ? AppColors.amber : null,
              border: isToday || selected
                  ? Border.all(
                      color: selected && !isToday
                          ? AppColors.textSecondary
                          : AppColors.amber,
                      width: 2,
                    )
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: style?.copyWith(
                color: studied ? AppColors.onAmber : AppColors.textPrimary,
                fontWeight: studied ? FontWeight.w700 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stacked bar of the four word states with a counted legend.
/// The legend names every state, so color is never the only cue.
class _StateBar extends StatelessWidget {
  const _StateBar({required this.counts});

  final Map<WordState, int> counts;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = counts.values.fold(0, (a, b) => a + b);
    final present = WordState.values.where((s) => counts[s]! > 0).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (total == 0)
          Text('Henüz kelime yok.',
              style: text.bodySmall?.copyWith(color: AppColors.textMuted))
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  for (var i = 0; i < present.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2), // surface gap
                    Expanded(
                      flex: counts[present[i]]!,
                      child: Tooltip(
                        message:
                            '${present[i].label}: ${counts[present[i]]}',
                        child: ColoredBox(color: present[i].color),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final s in WordState.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration:
                        BoxDecoration(color: s.color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text('${s.label} ${counts[s]}', style: text.bodySmall),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Last 6 weeks of newly Learned words, one bar per week (Monday start).
/// Single series, so no legend; tap/hover a bar for its number.
class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.weeks});

  final List<({DateTime start, int count})> weeks;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final max = weeks.fold(0, (m, w) => w.count > m ? w.count : m);
    const plotHeight = 110.0;
    return Column(
      children: [
        SizedBox(
          height: plotHeight + 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < weeks.length; i++)
                Expanded(
                  child: Tooltip(
                    message: '${formatDate(weeks[i].start)} haftası: '
                        '${weeks[i].count} kelime',
                    triggerMode: TooltipTriggerMode.tap,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Only the current week carries a number label.
                        if (i == weeks.length - 1)
                          Text('${weeks[i].count}',
                              style: text.labelSmall?.copyWith(
                                  color: AppColors.textPrimary)),
                        const SizedBox(height: 4),
                        Container(
                          width: 22,
                          height: max == 0
                              ? 2
                              : (weeks[i].count / max * plotHeight)
                                  .clamp(2, plotHeight),
                          decoration: BoxDecoration(
                            color: weeks[i].count == 0
                                ? AppColors.divider
                                : AppColors.learned,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < weeks.length; i++)
              Expanded(
                child: Text(
                  i == weeks.length - 1
                      ? 'Bu hafta'
                      : '${weeks[i].start.day}.${weeks[i].start.month}',
                  textAlign: TextAlign.center,
                  style:
                      text.labelSmall?.copyWith(color: AppColors.textMuted),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _LevelHistory extends StatelessWidget {
  const _LevelHistory({required this.rows});

  final List<LevelHistoryData> rows;

  static const _sources = {
    'test': 'Seviye testi',
    'manual': 'Elle seçildi',
    'feedback': '2 kez üst üste "Çok kolay" / "Çok zor" dedin',
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (rows.isEmpty) {
      return Text('Kayıt yok.',
          style: text.bodySmall?.copyWith(color: AppColors.textMuted));
    }
    return Column(
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(r.level,
                      style: text.titleSmall
                          ?.copyWith(color: AppColors.amber)),
                ),
                Expanded(
                  child: Text(_sources[r.source] ?? r.source,
                      style: text.bodyMedium),
                ),
                Text(formatDate(r.date.toLocal()),
                    style: text.bodySmall
                        ?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
      ],
    );
  }
}
