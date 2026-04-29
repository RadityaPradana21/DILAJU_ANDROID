import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controller.dart';
import 'quiz_screen.dart';
import 'enhanced_quiz_screen.dart';

class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key, required this.moduleId, required this.moduleTitle});

  final String moduleId;
  final String moduleTitle;

  Color _getStatusColor(int status) {
    switch (status) {
      case 0: // notStarted - biru/putih
        return Colors.blue.shade50;
      case 1: // inProgress - kuning
        return Colors.amber.shade50;
      case 2: // completed - hijau
        return Colors.green.shade50;
      default:
        return Colors.grey.shade50;
    }
  }

  Color _getStatusBorderColor(int status) {
    switch (status) {
      case 0: // notStarted - biru/putih
        return Colors.blue.shade300;
      case 1: // inProgress - kuning
        return Colors.amber.shade300;
      case 2: // completed - hijau
        return Colors.green.shade300;
      default:
        return Colors.grey.shade300;
    }
  }

  String _getStatusText(int status) {
    switch (status) {
      case 0:
        return 'Belum Dipelajari';
      case 1:
        return 'Sedang Dipelajari';
      case 2:
        return 'Selesai Dipelajari';
      default:
        return 'Belum Dipelajari';
    }
  }

  IconData _getStatusIcon(int status) {
    switch (status) {
      case 0:
        return Icons.radio_button_unchecked;
      case 1:
        return Icons.pending;
      case 2:
        return Icons.check_circle;
      default:
        return Icons.radio_button_unchecked;
    }
  }

  Color _getStatusIconColor(int status) {
    switch (status) {
      case 0:
        return Colors.blue.shade600;
      case 1:
        return Colors.amber.shade600;
      case 2:
        return Colors.green.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(moduleTitle),
        backgroundColor: const Color(0xFF14AFE8),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EnhancedQuizScreen(
                  moduleId: moduleId,
                  moduleTitle: moduleTitle,
                ),
              ),
            ),
            icon: const Icon(Icons.quiz),
            tooltip: 'Mulai Quiz Komprehensif',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.materialsStream(moduleId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData) {
            return const Center(child: Text('Tidak dapat memuat data'));
          }
          
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.book_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada materi di modul ini',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          
          return Column(
            children: [
              // Quiz Button
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EnhancedQuizScreen(
                        moduleId: moduleId,
                        moduleTitle: moduleTitle,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Ayo Mulai Quiz'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF14AFE8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              
              // Materials List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final material = docs[i];
                    final data = material.data();
                    final status = (data['status'] as int?) ?? 0;
                    final title = (data['title'] as String?) ?? 'Materi';
                    final content = (data['content'] as String?) ?? '';
                    
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getStatusBorderColor(status),
                            width: 2,
                          ),
                          color: _getStatusColor(status),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Status Badge
                              Row(
                                children: [
                                  Icon(
                                    _getStatusIcon(status),
                                    color: _getStatusIconColor(status),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _getStatusBorderColor(status).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _getStatusText(status),
                                      style: TextStyle(
                                        color: _getStatusIconColor(status),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 12),
                              
                              // Material Title
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              
                              const SizedBox(height: 8),
                              
                              // Material Content
                              Text(
                                content,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  height: 1.4,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              
                              const SizedBox(height: 16),
                              
                              // Action Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        // TODO: Navigate to material detail
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Fitur detail materi akan segera hadir')),
                                        );
                                      },
                                      icon: const Icon(Icons.menu_book, size: 16),
                                      label: const Text('Baca Materi'),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => QuizScreen(
                                            moduleId: moduleId,
                                            materialId: material.id,
                                            question: (data['quizQuestion'] as String?) ?? 'Soal belum tersedia',
                                            options: List<String>.from(
                                              (data['quizOptions'] as List?) ?? const <String>['-', '-', '-', '-'],
                                            ),
                                            correctIndex: (data['quizCorrectIndex'] as int?) ?? 0,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(Icons.quiz, size: 16),
                                      label: const Text('Quiz'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF14AFE8),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 8),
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
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

