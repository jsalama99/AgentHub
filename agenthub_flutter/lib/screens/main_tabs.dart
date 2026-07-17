import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_manager.dart';
import 'browse_projects_screen.dart';
import 'contracts_screen.dart';
import 'home_screen.dart';
import 'messages_screen.dart';
import 'my_projects_screen.dart';
import 'my_work_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

/// Mirrors [MainTabView] / [ClientTabView] / [DeveloperTabView] from SwiftUI.
class MainTabs extends StatelessWidget {
  const MainTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthManager>().selectedRole;

    return role == UserRole.hiring ? const _ClientTabs() : const _DeveloperTabs();
  }
}

class _ClientTabs extends StatefulWidget {
  const _ClientTabs();

  @override
  State<_ClientTabs> createState() => _ClientTabsState();
}

class _ClientTabsState extends State<_ClientTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const MyProjectsScreen(),
      const SearchScreen(),
      const ContractsScreen(),
      const MessagesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.work_outline), selectedIcon: Icon(Icons.work), label: 'My Projects'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Find Agents'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Contracts'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _DeveloperTabs extends StatefulWidget {
  const _DeveloperTabs();

  @override
  State<_DeveloperTabs> createState() => _DeveloperTabsState();
}

class _DeveloperTabsState extends State<_DeveloperTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomeScreen(),
      const BrowseProjectsScreen(),
      const MyWorkScreen(),
      const MessagesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.work_outline), selectedIcon: Icon(Icons.work), label: 'Browse'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'My Work'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
