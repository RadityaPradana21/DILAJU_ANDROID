import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../controller.dart';

class EnhancedQuizScreen extends StatefulWidget {
  const EnhancedQuizScreen({
    super.key,
    required this.moduleId,
    required this.moduleTitle,
  });

  final String moduleId;
  final String moduleTitle;

  @override
  State<EnhancedQuizScreen> createState() => _EnhancedQuizScreenState();
}

class _EnhancedQuizScreenState extends State<EnhancedQuizScreen> {
  int currentQuestionIndex = 0;
  int lives = 3;
  int points = 0;
  int correctAnswers = 0;
  int? selectedAnswer;
  bool answered = false;
  bool loading = true;
  List<Map<String, dynamic>> questions = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final app = InheritedController.of(context);
      
      // Get all materials for this module
      final materialsSnapshot = await FirebaseFirestore.instance
          .collection('modules')
          .doc(widget.moduleId)
          .collection('materials')
          .orderBy('order')
          .get();
      
      List<Map<String, dynamic>> allQuestions = [];
      
      // Get quiz questions from each material
      for (final material in materialsSnapshot.docs) {
        final quizzesSnapshot = await material.reference
            .collection('quizzes')
            .orderBy('order')
            .get();
        
        for (final quiz in quizzesSnapshot.docs) {
          final data = quiz.data();
          allQuestions.add({
            'id': quiz.id,
            'question': data['question'] ?? '',
            'options': List<String>.from(data['options'] ?? []),
            'correctAnswerIndex': data['correctAnswerIndex'] ?? 0,
          });
        }
      }
      
      // Take first 10 questions or pad with default questions
      if (allQuestions.length < 10) {
        for (int i = allQuestions.length; i < 10; i++) {
          allQuestions.add({
            'id': 'default_$i',
            'question': 'Pertanyaan ${i + 1}: Apa yang harus Anda lakukan saat berkendara?',
            'options': [
              'Patuhi rambu lalu lintas',
              'Laju sesuai batas maksimal',
              'Berhati-hati di persimpangan',
              'Semua jawaban benar',
            ],
            'correctAnswerIndex': 3,
          });
        }
      } else {
        allQuestions = allQuestions.take(10).toList();
      }
      
      // Shuffle questions
      allQuestions.shuffle();
      
      setState(() {
        questions = allQuestions;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat soal: $e')),
        );
      }
    }
  }

  void _answerQuestion() async {
    if (selectedAnswer == null || answered) return;
    
    final app = InheritedController.of(context);
    final currentQuestion = questions[currentQuestionIndex];
    final isCorrect = selectedAnswer == currentQuestion['correctAnswerIndex'];
    
    setState(() {
      answered = true;
      if (isCorrect) {
        points += 10;
        correctAnswers++;
      } else {
        lives--;
      }
    });
    
    // Wait a moment to show feedback
    await Future.delayed(const Duration(seconds: 1));
    
    if (!mounted) return;
    
    if (lives <= 0) {
      _showGameOver();
    } else if (currentQuestionIndex >= 9) {
      _showSuccess();
    } else {
      setState(() {
        currentQuestionIndex++;
        selectedAnswer = null;
        answered = false;
      });
    }
  }

  void _showGameOver() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => QuizResultScreen(
          moduleId: widget.moduleId,
          moduleTitle: widget.moduleTitle,
          success: false,
          points: points,
          correctAnswers: correctAnswers,
          livesRemaining: 0,
        ),
      ),
    );
  }

  void _showSuccess() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => QuizResultScreen(
          moduleId: widget.moduleId,
          moduleTitle: widget.moduleTitle,
          success: true,
          points: points,
          correctAnswers: correctAnswers,
          livesRemaining: lives,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Quiz - ${widget.moduleTitle}'),
          backgroundColor: const Color(0xFF14AFE8),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Quiz - ${widget.moduleTitle}'),
          backgroundColor: const Color(0xFF14AFE8),
        ),
        body: const Center(
          child: Text('Tidak ada soal tersedia'),
        ),
      );
    }

    final currentQuestion = questions[currentQuestionIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz - ${widget.moduleTitle}'),
        backgroundColor: const Color(0xFF14AFE8),
        actions: [
          // Lives display
          Row(
            children: List.generate(3, (index) {
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  index < lives ? Icons.favorite : Icons.heart_broken,
                  color: index < lives ? Colors.red : Colors.grey,
                  size: 24,
                ),
              );
            }),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            LinearProgressIndicator(
              value: (currentQuestionIndex + 1) / 10,
              backgroundColor: Colors.grey.shade300,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF14AFE8)),
            ),
            const SizedBox(height: 8),
            Text(
              'Soal ${currentQuestionIndex + 1} dari 10',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            
            // Question
            Text(
              currentQuestion['question'],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            
            // Options
            ...currentQuestion['options'].asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isSelected = selectedAnswer == index;
              final isCorrect = index == currentQuestion['correctAnswerIndex'];
              
              Color? backgroundColor;
              Color? borderColor;
              Color? iconColor;
              
              if (answered) {
                if (isCorrect) {
                  backgroundColor = Colors.green.shade50;
                  borderColor = Colors.green;
                  iconColor = Colors.green;
                } else if (isSelected && !isCorrect) {
                  backgroundColor = Colors.red.shade50;
                  borderColor = Colors.red;
                  iconColor = Colors.red;
                }
              } else if (isSelected) {
                backgroundColor = const Color(0xFF14AFE8).withOpacity(0.1);
                borderColor = const Color(0xFF14AFE8);
                iconColor = const Color(0xFF14AFE8);
              }
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: answered ? null : () => setState(() => selectedAnswer = index),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: backgroundColor ?? Colors.white,
                      border: Border.all(
                        color: borderColor ?? Colors.grey.shade300,
                        width: isSelected || answered ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: backgroundColor ?? Colors.grey.shade100,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: borderColor ?? Colors.grey.shade400,
                            ),
                          ),
                          child: Center(
                            child: answered && isCorrect
                                ? Icon(Icons.check, color: iconColor, size: 18)
                                : answered && isSelected && !isCorrect
                                    ? Icon(Icons.close, color: iconColor, size: 18)
                                    : Text(
                                        String.fromCharCode(65 + index as int),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: isSelected ? iconColor : Colors.grey.shade600,
                                        ),
                                      ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: answered && isCorrect
                                  ? Colors.green.shade700
                                  : answered && isSelected && !isCorrect
                                      ? Colors.red.shade700
                                      : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            
            const Spacer(),
            
            // Submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedAnswer == null || answered ? null : _answerQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF14AFE8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  answered ? 'Melanjutkan...' : 'Jawab',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.moduleId,
    required this.moduleTitle,
    required this.success,
    required this.points,
    required this.correctAnswers,
    required this.livesRemaining,
  });

  final String moduleId;
  final String moduleTitle;
  final bool success;
  final int points;
  final int correctAnswers;
  final int livesRemaining;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: success ? Colors.green.shade50 : Colors.red.shade50,
      appBar: AppBar(
        title: Text(success ? 'Quiz Berhasil!' : 'Game Over'),
        backgroundColor: success ? Colors.green : Colors.red,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: success ? Colors.green : Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  success ? Icons.emoji_events : Icons.heart_broken,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Title
              Text(
                success ? 'Yeay Anda Berhasil!' : 'Game Over',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: success ? Colors.green.shade700 : Colors.red.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Message
              Text(
                success
                    ? 'Anda telah menyelesaikan quiz dengan baik!'
                    : 'Nyawa Anda habis. Coba lagi ya!',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 32),
              
              // Stats Card
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _buildStatRow(
                        icon: Icons.quiz,
                        label: 'Jawaban Benar',
                        value: '$correctAnswers/10',
                        color: Colors.blue,
                      ),
                      const Divider(),
                      _buildStatRow(
                        icon: Icons.star,
                        label: 'Total Poin',
                        value: '$points',
                        color: Colors.amber,
                      ),
                      const Divider(),
                      _buildStatRow(
                        icon: Icons.favorite,
                        label: 'Nyawa Sisa',
                        value: '$livesRemaining',
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Buttons
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF14AFE8),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Kembali ke Beranda',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => EnhancedQuizScreen(
                              moduleId: moduleId,
                              moduleTitle: moduleTitle,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Coba Lagi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
