import 'package:flutter/material.dart';

import '../models.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'requests_screen.dart';
import 'search_screen.dart';

class UserShell extends StatefulWidget {
  final AppUser me;
  const UserShell({super.key, required this.me});

  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final me = widget.me;
    final pages = <Widget>[
      HomeScreen(me: me, goTo: (i) => setState(() => _i = i)),
      SearchScreen(me: me),
      RequestsScreen(me: me),
      MapScreen(me: me),
      ProfileScreen(me: me),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _i, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (i) => setState(() => _i = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Requests'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
