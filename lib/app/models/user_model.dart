import 'package:cloud_firestore/cloud_firestore.dart';

enum AppRole { user, admin }

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final AppRole role;
  final int totalPoints;
  final int quizzesCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.role,
    this.totalPoints = 0,
    this.quizzesCompleted = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      name: data['name'] ?? 'User DILAJU',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      role: AppRole.values[data['role'] ?? 0],
      totalPoints: data['totalPoints'] ?? 0,
      quizzesCompleted: data['quizzesCompleted'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'role': role.index,
      'totalPoints': totalPoints,
      'quizzesCompleted': quizzesCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

class LeaderboardEntry {
  final String userId;
  final String name;
  final String? photoUrl;
  final int score;
  final int rank;
  final DateTime updatedAt;

  LeaderboardEntry({
    required this.userId,
    required this.name,
    this.photoUrl,
    required this.score,
    required this.rank,
    required this.updatedAt,
  });

  factory LeaderboardEntry.fromFirestore(Map<String, dynamic> data, String userId, int rank) {
    return LeaderboardEntry(
      userId: userId,
      name: data['name'] ?? 'Anonymous',
      photoUrl: data['photoUrl'],
      score: data['score'] ?? 0,
      rank: rank,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class RewardModel {
  final String id;
  final String name;
  final String description;
  final int points;
  final int stock;
  final String imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  RewardModel({
    required this.id,
    required this.name,
    required this.description,
    required this.points,
    required this.stock,
    required this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RewardModel.fromFirestore(Map<String, dynamic> data, String id) {
    return RewardModel(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      points: data['points'] ?? 0,
      stock: data['stock'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'points': points,
      'stock': stock,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

enum AppRole {
  user,
  admin,
}
