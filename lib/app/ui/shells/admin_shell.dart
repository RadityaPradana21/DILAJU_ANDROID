import 'package:flutter/material.dart';

import '../../controller.dart';
import '../admin/admin_edukasi_screen.dart';
import '../admin/admin_hadiah_screen.dart';
import '../admin/admin_users_screen.dart';
import '../user/profile_screen.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    final pages = const [
      AdminEdukasiScreen(),
      AdminHadiahScreen(),
      AdminUsersScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: pages[app.navAdminIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.navAdminIndex,
        onDestinationSelected: app.setAdminTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Edukasi'),
          NavigationDestination(icon: Icon(Icons.card_giftcard_outlined), label: 'Hadiah'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'User'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}

