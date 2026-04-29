import 'package:flutter/material.dart';

import '../../controller.dart';
import '../user/home_screen.dart';
import '../user/leaderboard_screen.dart';
import '../user/profile_screen.dart';

class UserShell extends StatelessWidget {
  const UserShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    final screens = const [UserHomeScreen(), LeaderboardScreen(), ProfileScreen()];

    return Scaffold(
      body: screens[app.navUserIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.navUserIndex,
        onDestinationSelected: app.setUserTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Rank'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}

