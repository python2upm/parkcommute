import 'package:flutter/material.dart';
import '../features/pass/active_pass_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/stations/stations_list_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.uid});
  final String uid;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        // IndexedStack keeps the pass timer running on every tab.
        body: IndexedStack(index: tab, children: [
          StationsListScreen(uid: widget.uid),
          ActivePassScreen(uid: widget.uid),
          ProfileScreen(uid: widget.uid),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.local_parking), label: 'Stations'),
            NavigationDestination(icon: Icon(Icons.confirmation_number), label: 'My Pass'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      );
}
