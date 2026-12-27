import 'package:flutter/material.dart';

import '../../level/cefr_level.dart';
import '../../theme/app_colors.dart';
import 'level_flow.dart';

/// Level test result (PRD §4): big badge, description, scale,
/// "approximate" note, Start button, manual pick link.
class LevelResultScreen extends StatelessWidget {
  const LevelResultScreen({
    super.key,
    required this.level,
    required this.firstRun,
  });

  final CefrLevel level;
  final bool firstRun;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return PopScope(
      canPop: !firstRun,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
            child: Column(
              children: [
                const Spacer(),
                Text('Seviyen',
                    style: text.titleMedium
                        ?.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                Container(
                  width: 140,
                  height: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.cardHighlight,
                    border: Border.all(color: AppColors.amber, width: 3),
                  ),
                  child: Text(
                    level.code,
                    style: text.displayMedium?.copyWith(
                      color: AppColors.amber,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  level.description,
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
                const SizedBox(height: 28),
                _LevelScale(current: level),
                const SizedBox(height: 20),
                Text(
                  'Sonuç yaklaşık. Okurken "Çok kolay / Çok zor" dedikçe '
                  'seviyen kendiliğinden ayarlanır.',
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => completeLevelFlow(
                      context,
                      level: level,
                      source: LevelSource.test,
                      firstRun: firstRun,
                    ),
                    child: const Text('Başla'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary),
                  onPressed: () async {
                    final picked =
                        await showLevelPicker(context, current: level);
                    if (picked == null || !context.mounted) return;
                    await completeLevelFlow(
                      context,
                      level: picked,
                      source: LevelSource.manual,
                      firstRun: firstRun,
                    );
                  },
                  child: const Text('Seviyeyi elle seç'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelScale extends StatelessWidget {
  const _LevelScale({required this.current});

  final CefrLevel current;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        for (final level in CefrLevel.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: level.index <= current.index
                          ? AppColors.amber
                          : AppColors.divider,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    level.code,
                    style: text.labelSmall?.copyWith(
                      color: level == current
                          ? AppColors.amber
                          : AppColors.textMuted,
                      fontWeight:
                          level == current ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
