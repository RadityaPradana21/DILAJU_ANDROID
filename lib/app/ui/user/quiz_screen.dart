import 'package:flutter/material.dart';

import '../../controller.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.moduleId,
    required this.materialId,
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  final String moduleId;
  final String materialId;
  final String question;
  final List<String> options;
  final int correctIndex;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int? selected;
  bool submitted = false;

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.question, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...widget.options.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            Color? bg;
            if (submitted) {
              if (index == widget.correctIndex) bg = Colors.green.shade100;
              if (selected == index && selected != widget.correctIndex) bg = Colors.red.shade100;
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: submitted ? null : () => setState(() => selected = index),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bg ?? Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: selected == index ? const Color(0xFF14AFE8) : Colors.black26,
                    ),
                  ),
                  child: Row(children: [
                    CircleAvatar(child: Text(String.fromCharCode(65 + index))),
                    const SizedBox(width: 12),
                    Expanded(child: Text(option, style: const TextStyle(fontWeight: FontWeight.w600))),
                  ]),
                ),
              ),
            );
          }),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selected == null
                  ? null
                  : () async {
                      if (!submitted) {
                        await app.submitQuiz(
                          moduleId: widget.moduleId,
                          materialId: widget.materialId,
                          selectedIndex: selected!,
                          correctIndex: widget.correctIndex,
                        );
                        setState(() => submitted = true);
                      } else {
                        if (!mounted) return;
                        Navigator.pop(context);
                      }
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(submitted ? 'Kembali' : 'Selesai'),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

