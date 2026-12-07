import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/diary/ui/diary_screen.dart';
import '../../features/log/data/repeat_request.dart';
import '../../features/log/ui/log_screen.dart';
import '../../features/pantry/ui/pantry_screen.dart';
import 'tab_request.dart';

/// Hosts the main tabs and the bottom navigation bar.
///
/// Tabs are kept alive in an [IndexedStack] so each one keeps its state
/// (scroll position, half-filled forms) when you switch away and back.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // A tab asked for before the shell existed, like the Pantry from the
    // welcome pages.
    final requested = ref.read(tabRequestProvider);
    if (requested != null) {
      _index = requested.index;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(tabRequestProvider.notifier).clear();
      });
    }
  }

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: 'Diary',
    ),
    NavigationDestination(
      icon: Icon(Icons.add_circle_outline),
      selectedIcon: Icon(Icons.add_circle),
      label: 'Log',
    ),
    NavigationDestination(
      icon: Icon(Icons.kitchen_outlined),
      selectedIcon: Icon(Icons.kitchen),
      label: 'Pantry',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Repeating a shot opens the Log tab, where the form fills itself in.
    ref.listen(repeatRequestProvider, (_, request) {
      if (request != null) setState(() => _index = 1);
    });
    ref.listen(tabRequestProvider, (_, tab) {
      if (tab == null) return;
      setState(() => _index = tab.index);
      ref.read(tabRequestProvider.notifier).clear();
    });
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const DiaryScreen(),
          LogScreen(onSaved: () => setState(() => _index = 0)),
          const PantryScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: _destinations,
      ),
    );
  }
}
