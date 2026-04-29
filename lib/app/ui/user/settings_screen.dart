import 'package:flutter/material.dart';

import '../../controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            value: app.darkMode,
            title: const Text('Dark Mode'),
            onChanged: app.setDarkMode,
          ),
          SwitchListTile(
            value: app.musicEnabled,
            title: const Text('Music Activity (default OFF)'),
            subtitle: const Text('Shape of My Heart - Backstreet Boys'),
            onChanged: app.setMusic,
          ),
          const ListTile(
            title: Text('Notifikasi'),
            subtitle: Text('Pengingat belajar, update reward, dan keamanan akun'),
          ),
          const ListTile(
            title: Text('Privasi & Data'),
            subtitle: Text('Manajemen data akun, sesi aktif, dan kebijakan akses'),
          ),
        ],
      ),
    );
  }
}

