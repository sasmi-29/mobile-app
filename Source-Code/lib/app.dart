import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'core/theme/app_theme.dart';
import 'data/tevora_store.dart';
import 'screens/home_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/resources_screen.dart';
import 'screens/teams_screen.dart';

class TevoraApp extends StatelessWidget {
  const TevoraApp({super.key, required this.store});

  final TevoraStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: store.themeMode,
          home: TevoraShell(store: store),
        );
      },
    );
  }
}

class TevoraShell extends StatefulWidget {
  const TevoraShell({super.key, required this.store});

  final TevoraStore store;

  @override
  State<TevoraShell> createState() => _TevoraShellState();
}

class _TevoraShellState extends State<TevoraShell> {
  int _selectedIndex = 0;

  void _setTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(store: widget.store, onNavigateTab: _setTab),
      TeamsScreen(store: widget.store),
      PlanScreen(store: widget.store),
      ResourcesScreen(store: widget.store),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _setTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Teams',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Plan',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Resources',
          ),
        ],
      ),
    );
  }
}
