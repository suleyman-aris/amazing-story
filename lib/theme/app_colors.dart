import 'package:flutter/material.dart';

/// App palette. Dark is "Gece Kütüphanesi" (PRD §11); light is its
/// daytime pair with the same roles. Every color is a getter that
/// follows [isLight], so the whole app switches at once (Settings →
/// Tema). The app rebuilds every widget after a switch.
abstract final class AppColors {
  /// Set from the "theme" setting before the app starts.
  static bool isLight = false;

  static Color _pick(int dark, int light) => Color(isLight ? light : dark);

  static Color get background => _pick(0xFF0F1220, 0xFFF7F4EE);
  static Color get card => _pick(0xFF1B1F33, 0xFFFFFFFF);
  static Color get cardHighlight => _pick(0xFF2A2547, 0xFFEFEAF9);
  static Color get divider => _pick(0xFF2B3050, 0xFFE2DDEB);

  static Color get amber => _pick(0xFFF5B84B, 0xFFD18B16);
  static Color get purple => _pick(0xFFB9A8F5, 0xFF6F58D0);

  static Color get textPrimary => _pick(0xFFF2F3FA, 0xFF1B1F33);
  static Color get textSecondary => _pick(0xFFA9AEC9, 0xFF4F5573);
  static Color get textMuted => _pick(0xFF7C819E, 0xFF767B96);

  /// Text and icons drawn ON amber / green fills: dark in both themes.
  static const onAmber = Color(0xFF0F1220);

  // Word state colors (same everywhere in the app). Light mode uses
  // deeper steps so they stay readable on a white card.
  static Color get learning => _pick(0xFFF5B84B, 0xFFD18B16);
  static Color get reinforcing => _pick(0xFFF08A4B, 0xFFD9622A);
  static Color get learned => _pick(0xFF7DD3A0, 0xFF2E9A5E);
  static Color get review => _pick(0xFFB9A8F5, 0xFF6F58D0);
}
