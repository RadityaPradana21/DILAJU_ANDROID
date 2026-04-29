import 'package:cloud_firestore/cloud_firestore.dart';

class QuizModel {
  final String id;
  final String moduleId;
  final String materialId;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  QuizModel({
    required this.id,
    required this.moduleId,
    required this.materialId,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuizModel.fromFirestore(Map<String, dynamic> data, String id) {
    return QuizModel(
      id: id,
      moduleId: data['moduleId'] ?? '',
      materialId: data['materialId'] ?? '',
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctAnswerIndex: data['correctAnswerIndex'] ?? 0,
      order: data['order'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'moduleId': moduleId,
      'materialId': materialId,
      'question': question,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
      'order': order,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

class QuizResult {
  final String id;
  final String userId;
  final String moduleId;
  final int totalQuestions;
  final int correctAnswers;
  final int points;
  final int livesRemaining;
  final bool completed;
  final DateTime createdAt;

  QuizResult({
    required this.id,
    required this.userId,
    required this.moduleId,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.points,
    required this.livesRemaining,
    required this.completed,
    required this.createdAt,
  });

  factory QuizResult.fromFirestore(Map<String, dynamic> data, String id) {
    return QuizResult(
      id: id,
      userId: data['userId'] ?? '',
      moduleId: data['moduleId'] ?? '',
      totalQuestions: data['totalQuestions'] ?? 10,
      correctAnswers: data['correctAnswers'] ?? 0,
      points: data['points'] ?? 0,
      livesRemaining: data['livesRemaining'] ?? 0,
      completed: data['completed'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'moduleId': moduleId,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'points': points,
      'livesRemaining': livesRemaining,
      'completed': completed,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
