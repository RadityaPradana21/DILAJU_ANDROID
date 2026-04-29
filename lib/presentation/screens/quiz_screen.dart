import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int score = 0;

  void answer(bool correct) {
    if (correct) score += 10;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(correct ? "Benar!" : "Salah!"),
        content: Text("Score: $score"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Next"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quiz")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Lampu merah artinya?"),
          ElevatedButton(onPressed: () => answer(true), child: const Text("Berhenti")),
          ElevatedButton(onPressed: () => answer(false), child: const Text("Jalan")),
        ],
      ),
    );
  }
}