import 'package:flutter/material.dart';
import 'materi_screen.dart';
import 'quiz_screen.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget menuButton(BuildContext context, String title, IconData icon, Widget page) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Text(title),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DILAJU Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            menuButton(context, "Materi", Icons.menu_book, const MateriScreen()),
            const SizedBox(height: 10),
            menuButton(context, "Quiz", Icons.quiz, const QuizScreen()),
            const SizedBox(height: 10),
            menuButton(context, "Leaderboard", Icons.leaderboard, const LeaderboardScreen()),
            const SizedBox(height: 10),
            menuButton(context, "Profile", Icons.person, const ProfileScreen()),
          ],
        ),
      ),
    );
  }
}