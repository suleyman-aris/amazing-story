import '../story/story_repository.dart' show dayKey;

/// Current and longest streak (PRD §8).
typedef Streaks = ({int current, int longest});

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// [studied] holds the dayKeys of days with at least one finished story.
/// Today not studied yet does not break the streak: it still counts
/// up to yesterday until the day ends (local midnight).
Streaks computeStreaks(Set<String> studied, DateTime now) {
  final today = _day(now);

  var current = 0;
  var d = studied.contains(dayKey(today))
      ? today
      : today.subtract(const Duration(days: 1));
  while (studied.contains(dayKey(d))) {
    current++;
    d = DateTime(d.year, d.month, d.day - 1);
  }

  var longest = 0;
  var run = 0;
  DateTime? prev;
  final days = studied.map(DateTime.parse).toList()..sort();
  for (final day in days) {
    final isNext = prev != null &&
        DateTime(prev.year, prev.month, prev.day + 1) == day;
    run = isNext ? run + 1 : 1;
    if (run > longest) longest = run;
    prev = day;
  }
  return (current: current, longest: longest);
}

/// Monday of the week [d] is in.
DateTime weekStart(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));

/// Words learned per week for the last [weeks] weeks, oldest first.
/// The last entry is the current week.
List<({DateTime start, int count})> weeklyLearned(
  Iterable<DateTime> learnedAt,
  DateTime now, {
  int weeks = 6,
}) {
  final thisWeek = weekStart(now);
  final starts = [
    for (var i = weeks - 1; i >= 0; i--)
      DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7 * i),
  ];
  final counts = List.filled(weeks, 0);
  for (final at in learnedAt) {
    final w = weekStart(at);
    final i = starts.indexOf(w);
    if (i >= 0) counts[i]++;
  }
  return [
    for (var i = 0; i < weeks; i++) (start: starts[i], count: counts[i]),
  ];
}

/// Cells of a month grid starting on Monday: null = padding cell.
List<DateTime?> monthGrid(int year, int month) {
  final first = DateTime(year, month);
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final lead = first.weekday - DateTime.monday;
  final cells = <DateTime?>[
    for (var i = 0; i < lead; i++) null,
    for (var d = 1; d <= daysInMonth; d++) DateTime(year, month, d),
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return cells;
}

/// "12 dk" / "1 sa 5 dk".
String formatDuration(int seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 60) return '$minutes dk';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '$h sa' : '$h sa $m dk';
}

const trMonths = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

const trWeekdaysShort = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];

/// "16 Aralık 2026"
String formatDate(DateTime d) => '${d.day} ${trMonths[d.month - 1]} ${d.year}';
