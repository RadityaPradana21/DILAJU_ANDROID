import 'package:flutter/material.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final users = ["Radit - 100", "Budi - 80", "Siti - 60"];

    return Scaffold(
      appBar: AppBar(title: const Text("Leaderboard")),
      body: ListView(
        children: users.map((e) => ListTile(title: Text(e))).toList(),
      ),
    );
  }
}