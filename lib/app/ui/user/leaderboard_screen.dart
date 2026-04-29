import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controller.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.leaderboardStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Leaderboard', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...docs.asMap().entries.map((entry) {
                final rank = entry.key + 1;
                final data = entry.value.data();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('$rank')),
                    title: Text((data['name'] as String?) ?? 'User'),
                    subtitle: Text('${(data['score'] as num?)?.toInt() ?? 0} pts'),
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

