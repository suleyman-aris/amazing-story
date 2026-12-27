import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Word lifecycle states (PRD §5). Stored in the DB by [name].
enum WordState {
  learning('Learning'),
  reinforcing('Reinforcing'),
  learned('Learned'),
  review('Review');

  const WordState(this.label);
  final String label;

  /// Follows the current theme (AppColors are getters).
  Color get color => switch (this) {
        learning => AppColors.learning,
        reinforcing => AppColors.reinforcing,
        learned => AppColors.learned,
        review => AppColors.review,
      };

  static WordState fromName(String name) =>
      values.firstWhere((s) => s.name == name, orElse: () => learning);
}
