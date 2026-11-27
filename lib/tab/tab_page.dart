import 'package:flutter/material.dart';

import '../logic/pantry_store.dart';
import '../ui/main/main_screen.dart';
import '../ui/pantry/pantry_page.dart';
import '../ui/settings/settings_page.dart';

class BottomNavTab extends StatefulWidget {
  const BottomNavTab({super.key});

  @override
  State<BottomNavTab> createState() => _BottomNavTabState();
}

class _BottomNavTabState extends State<BottomNavTab> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load once for the signed-in user; Cook and Pantry both listen to it.
    PantryStore.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps each tab's scroll position and search text.
      body: IndexedStack(
        index: _currentIndex,
        children: [
          MainScreen(onOpenPantry: () => setState(() => _currentIndex = 1)),
          const PantryPage(),
          const UserSetting(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.soup_kitchen_outlined),
            selectedIcon: Icon(Icons.soup_kitchen),
            label: 'Cook',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Pantry',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
