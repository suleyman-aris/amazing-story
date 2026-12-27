import 'package:flutter/foundation.dart';

import 'services.dart';
import 'theme/app_colors.dart';

/// Light theme on/off ("theme" setting: dark | light). The app root
/// listens to it and rebuilds every widget when it changes.
final lightTheme = ValueNotifier<bool>(false);

const ttsSpeedKey = 'tts_speed';
const themeKey = 'theme';

/// Speed slider range in Settings (1.0 = normal).
const ttsSpeedMin = 0.5;
const ttsSpeedMax = 1.5;

/// Reads voice speed and theme from the DB. Called at start and after
/// a backup is imported.
Future<void> loadAppSettings() async {
  final speed = double.tryParse(await db.getSetting(ttsSpeedKey) ?? '');
  tts.speed = (speed ?? 1.0).clamp(ttsSpeedMin, ttsSpeedMax);
  final light = await db.getSetting(themeKey) == 'light';
  AppColors.isLight = light;
  lightTheme.value = light;
}

Future<void> setLightTheme(bool light) async {
  AppColors.isLight = light;
  lightTheme.value = light;
  await db.setSetting(themeKey, light ? 'light' : 'dark');
}

Future<void> setTtsSpeed(double speed) async {
  tts.speed = speed;
  await db.setSetting(ttsSpeedKey, speed.toStringAsFixed(1));
}
