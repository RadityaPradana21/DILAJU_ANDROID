import 'package:cloud_firestore/cloud_firestore.dart';

class ModuleModel {
  final String id;
  final String title;
  final String subtitle;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  ModuleModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ModuleModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ModuleModel(
      id: id,
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      order: data['order'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'subtitle': subtitle,
      'order': order,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

class MaterialModel {
  final String id;
  final String moduleId;
  final String title;
  final String content;
  final MaterialStatus status;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaterialModel({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.content,
    required this.status,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MaterialModel.fromFirestore(Map<String, dynamic> data, String id) {
    return MaterialModel(
      id: id,
      moduleId: data['moduleId'] ?? '',
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      status: MaterialStatus.values[data['status'] ?? 0],
      order: data['order'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'moduleId': moduleId,
      'title': title,
      'content': content,
      'status': status.index,
      'order': order,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

enum MaterialStatus {
  notStarted, // belum dipelajari - biru/putih
  inProgress, // sedang dipelajari - kuning
  completed, // selesai dipelajari - hijau
}
