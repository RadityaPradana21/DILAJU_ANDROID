import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controller.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.usersStream(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Kelola User', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...docs.map((doc) {
                final data = doc.data();
                final name = (data['name'] as String?) ?? '-';
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(name.isEmpty ? 'U' : name.substring(0, 1).toUpperCase())),
                    title: Text(name),
                    subtitle: Text((data['email'] as String?) ?? '-'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => app.deleteUserDoc(doc.id),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

