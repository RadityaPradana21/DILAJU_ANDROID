import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controller.dart';
import 'module_screen.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF13AFE8), Color(0xFF2E61F6)]),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                'Halo, ${app.displayName}!',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white),
              ),
              const Text('Sudah siap belajar?', style: TextStyle(color: Colors.white70)),
            ]),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: app.modulesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('Belum ada modul. Tambahkan dari DILAMIN.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final module = docs[i];
                    final data = module.data();
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        title: Text(
                          (data['title'] as String?) ?? 'Modul',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text((data['subtitle'] as String?) ?? '-'),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0x2214AFE8),
                          child: Text('${i + 1}'),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ModuleScreen(
                              moduleId: module.id,
                              moduleTitle: (data['title'] as String?) ?? 'Modul',
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

