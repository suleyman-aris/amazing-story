import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services.dart';
import '../../story/story.dart';
import '../../story/story_repository.dart' show FinishSummary;
import '../../progress/progress_math.dart' show computeStreaks;
import 'reading_screen.dart';
import 'story_summary_screen.dart';

/// Opens a story from Home or Library.
/// Ready story: read it, then "Bitirdim" saves the result (PRD §5).
/// Read story: re-read only, nothing is saved.
Future<void> openStory(BuildContext context, StoryRow row) async {
  final story = Story.fromJsonString(row.json);
  debugPrint('Opening story ${row.id} "${story.title}": '
      '${(story.tappableShare * 100).round()}% of words have meanings');
  final navigator = Navigator.of(context);
  if (row.status == 'read') {
    await navigator.push<void>(MaterialPageRoute(
      builder: (_) => ReadingScreen(story: story, reread: true),
    ));
    return;
  }
  final result = await navigator.push<ReadingResult>(
    MaterialPageRoute(builder: (_) => ReadingScreen(story: story)),
  );
  if (result == null) return;
  final FinishSummary summary;
  try {
    summary = await storyRepo.finishStory(
      storyId: row.id,
      clickedLemmas: result.clickedForms.keys.toSet(),
      feedback: result.feedback,
      readSeconds: result.readSeconds,
    );
  } on StateError {
    return; // already finished (an old card was still on screen)
  }
  storyPool.fill(); // top the pool up with the new word states
  if (!context.mounted) return;

  final streak = computeStreaks(
    (await queries.readingDays()).keys.toSet(),
    DateTime.now(),
  ).current;
  final next = await storyRepo.nextReady();
  if (!context.mounted) return;
  final action = await navigator.push<SummaryAction>(MaterialPageRoute(
    builder: (_) => StorySummaryScreen(
      story: story,
      summary: summary,
      readSeconds: result.readSeconds,
      streak: streak,
      hasNext: next != null,
    ),
  ));
  if (action == SummaryAction.nextStory && next != null && context.mounted) {
    await openStory(context, next.$1);
  }
}
