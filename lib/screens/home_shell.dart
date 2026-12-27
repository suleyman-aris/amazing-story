import 'package:flutter/material.dart';

import '../widgets/bottom_bars/floating_bottom_bar.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'progress_screen.dart';
import 'words_screen.dart';

/// Selected tab; other screens set it to switch tabs (Home's
/// "tekrar bekleyen" card opens Kelimelerim).
final shellTab = ValueNotifier<int>(0);

/// Bottom navigation with 4 tabs (PRD §7). The reading screen is pushed
/// on top of this shell with Navigator, so the bar is hidden there.
/// The floating bar only changes [shellTab]; the pages stay in one
/// IndexedStack, so switching tabs keeps their state.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _pages = <Widget>[
    HomeScreen(),
    LibraryScreen(),
    WordsScreen(),
    ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: shellTab,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(index: index, children: _pages),
        bottomNavigationBar: FloatingBottomBar(
          currentIndex: index,
          onSelect: (i) => shellTab.value = i,
        ),
      ),
    );
  }
}
