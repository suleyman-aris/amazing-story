import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  /// Built from the current [AppColors] (dark or light).
  static ThemeData build() {
    final brightness = AppColors.isLight ? Brightness.light : Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final uiText = base.textTheme.apply(
      fontFamily: 'Inter',
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.amber,
        brightness: brightness,
      ).copyWith(
        surface: AppColors.background,
        primary: AppColors.amber,
        onPrimary: AppColors.onAmber,
        secondary: AppColors.purple,
        onSecondary: AppColors.onAmber,
        outline: AppColors.divider,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
      ),
      textTheme: uiText,
      dividerColor: AppColors.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: uiText.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: AppColors.onAmber,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: uiText.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: BorderSide(color: AppColors.divider),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.cardHighlight,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.amber
                : AppColors.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: s.contains(WidgetState.selected)
                ? AppColors.amber
                : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  /// Story body text: Lora, generous line height (PRD §7.2).
  static TextStyle storyText({double fontSize = 19}) => TextStyle(
        fontFamily: 'Lora',
        fontSize: fontSize,
        height: 1.75,
        color: AppColors.textPrimary,
      );
}
