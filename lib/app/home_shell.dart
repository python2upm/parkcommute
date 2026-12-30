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

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  int tab = 0;
  late final fade = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 220), value: 1);

  void go(int i) {
    if (i == tab) return;
    setState(() => tab = i);
    fade.forward(from: 0);
  }

  @override
  void dispose() {
    fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        // IndexedStack keeps the pass timer running on every tab.
        body: FadeTransition(
            opacity: fade,
            child: IndexedStack(index: tab, children: [

          StationsListScreen(uid: widget.uid),
          ActivePassScreen(uid: widget.uid, onFindStation: () => go(0)),
          ProfileScreen(uid: widget.uid),
        ])),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: go,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.local_parking), label: 'Stations'),
            NavigationDestination(icon: Icon(Icons.confirmation_number), label: 'My Pass'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      );
}
