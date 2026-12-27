import 'package:flutter/material.dart';

import '../services.dart';
import '../theme/app_colors.dart';

/// The one speaker icon used everywhere (PRD §11). Tap to speak,
/// tap again while playing to stop. Amber while its own text plays.
class SpeakButton extends StatelessWidget {
  const SpeakButton({
    super.key,
    required this.text,
    this.id,
    this.size = 24,
    this.tooltip = 'Dinle',
  });

  final String text;

  /// Distinguishes buttons that read the same text (e.g. 'story').
  final String? id;
  final double size;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final key = id ?? text;
    return ListenableBuilder(
      listenable: Listenable.merge([tts.speaking, tts.loading]),
      builder: (context, _) {
        final active = tts.speaking.value == key;
        final loading = tts.loading.value == key;
        return IconButton(
          tooltip: loading ? 'İngilizce ses indiriliyor…' : tooltip,
          iconSize: size,
          color: active ? AppColors.amber : AppColors.textSecondary,
          icon: loading
              ? SizedBox(
                  width: size * 0.8,
                  height: size * 0.8,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.amber),
                )
              : const Icon(Icons.volume_up_rounded),
          onPressed: () => tts.speak(text, id: key),
        );
      },
    );
  }
}
