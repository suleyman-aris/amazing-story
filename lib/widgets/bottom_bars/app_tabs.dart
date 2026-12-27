import 'package:flutter/material.dart';

/// One tab of the shell (PRD §7: Ana Sayfa, Kütüphane, Kelimelerim,
/// İlerleme).
class AppTab {
  const AppTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const appTabs = <AppTab>[
  AppTab(
    label: 'Ana Sayfa',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  AppTab(
    label: 'Kütüphane',
    icon: Icons.auto_stories_outlined,
    selectedIcon: Icons.auto_stories_rounded,
  ),
  AppTab(
    label: 'Kelimelerim',
    icon: Icons.translate_outlined,
    selectedIcon: Icons.translate_rounded,
  ),
  AppTab(
    label: 'İlerleme',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights_rounded,
  ),
];
