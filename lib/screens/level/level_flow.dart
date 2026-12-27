import 'package:flutter/material.dart';

import '../../level/cefr_level.dart';
import '../../services.dart';
import '../../theme/app_colors.dart';
import '../home_shell.dart';

/// Saves the chosen level and leaves the level test flow.
/// First launch: replace everything with the main app.
/// Otherwise (opened from Settings): go back.
Future<void> completeLevelFlow(
  BuildContext context, {
  required CefrLevel level,
  required LevelSource source,
  required bool firstRun,
}) async {
  await levelRepo.set(level, source);
  if (!context.mounted) return;
  final nav = Navigator.of(context);
  if (firstRun) {
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeShell()),
      (_) => false,
    );
  } else {
    nav.pop(level);
  }
}

/// Bottom sheet to pick a level by hand. Returns null if dismissed.
Future<CefrLevel?> showLevelPicker(BuildContext context, {CefrLevel? current}) {
  return showModalBottomSheet<CefrLevel>(
    context: context,
    backgroundColor: AppColors.card,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      final text = Theme.of(context).textTheme;
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Seviyeni seç', style: text.titleMedium),
            ),
            for (final level in CefrLevel.values)
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                selected: level == current,
                selectedTileColor: AppColors.cardHighlight,
                leading: SizedBox(
                  width: 44,
                  child: Text(
                    level.code,
                    style: text.titleMedium?.copyWith(
                      color: AppColors.amber,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(level.description, style: text.bodyMedium),
                onTap: () => Navigator.of(context).pop(level),
              ),
          ],
        ),
      );
    },
  );
}
