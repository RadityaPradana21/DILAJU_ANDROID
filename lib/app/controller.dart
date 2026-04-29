import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/module_model.dart';
import 'models/quiz_model.dart';
import 'models/user_model.dart';

class InheritedController extends InheritedNotifier<AppController> {
  const InheritedController({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<InheritedController>();
    if (inherited?.notifier == null) throw StateError('AppController not found');
    return inherited!.notifier!;
  }
}

class AppController extends ChangeNotifier {
  AppRole role = AppRole.user;
  bool bootstrapped = false;
  bool darkMode = false;
  bool musicEnabled = false;
  int navUserIndex = 0;
  int navAdminIndex = 0;
  String displayName = 'Guest';
  String email = '';

  final AudioPlayer _audio = AudioPlayer();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  SharedPreferences? _prefs;
  StreamSubscription<User?>? _authSub;

  User? get currentUser => _auth.currentUser;
  bool get loggedIn => currentUser != null;

  Future<void> bootstrap(AppRole? forcedRole) async {
    _prefs = await SharedPreferences.getInstance();
    darkMode = _prefs?.getBool('darkMode') ?? false;
    musicEnabled = _prefs?.getBool('musicEnabled') ?? false;
    role = forcedRole ?? AppRole.values[_prefs?.getInt('roleIndex') ?? 0];

    await _audio.setReleaseMode(ReleaseMode.loop);
    if (musicEnabled) {
      await _audio.play(AssetSource('audio/shape_of_my_heart.mp3'));
    }

    _authSub = _auth.authStateChanges().listen((_) async {
      await _hydrateProfile();
      notifyListeners();
    });

    await _hydrateProfile();
    bootstrapped = true;
    notifyListeners();
  }

  Future<void> _hydrateProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      displayName = 'Guest';
      email = '';
      return;
    }
    email = user.email ?? '';
    displayName = user.displayName ?? 'User DILAJU';
    try {
      final snapshot = await _db.collection('users').doc(user.uid).get();
      final data = snapshot.data();
      if (data != null) {
        displayName = (data['name'] as String?) ?? displayName;
        email = (data['email'] as String?) ?? email;
        role = ((data['role'] as String?) == 'admin') ? AppRole.admin : AppRole.user;
      } else {
        await upsertCurrentUser();
      }
    } catch (_) {}
  }

  Future<void> upsertCurrentUser({AppRole? forced}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final selected = forced ?? role;
    await _db.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': displayName,
      'email': user.email,
      'photoUrl': user.photoURL,
      'role': selected.name,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    role = selected;
    await _prefs?.setInt('roleIndex', role.index);
  }

  Future<void> signInGoogle(AppRole selectedRole) async {
    try {
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
      
      // Check if user is already signed in
      final currentUser = await googleSignIn.signInSilently();
      if (currentUser != null) {
        await googleSignIn.signOut();
      }
      
      final account = await googleSignIn.signIn();
      if (account == null) {
        throw Exception('Pembatalan login oleh pengguna');
      }
      
      final auth = await account.authentication;
      if (auth.idToken == null) {
        throw Exception('Tidak dapat mendapatkan ID token dari Google');
      }
      
      final credential = GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      );
      
      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user == null) {
        throw Exception('Gagal autentikasi dengan Firebase');
      }
      
      displayName = account.displayName ?? 'User DILAJU';
      role = selectedRole;
      await upsertCurrentUser(forced: selectedRole);
      notifyListeners();
    } catch (e) {
      throw Exception('Google Sign-In gagal: ${e.toString()}');
    }
  }

  Future<void> signInEmail({
    required String userEmail,
    required String password,
    required AppRole selectedRole,
  }) async {
    await _auth.signInWithEmailAndPassword(email: userEmail.trim(), password: password.trim());
    role = selectedRole;
    await upsertCurrentUser(forced: selectedRole);
    notifyListeners();
  }

  Future<void> signUpEmail({
    required String name,
    required String userEmail,
    required String password,
    required AppRole selectedRole,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: userEmail.trim(),
      password: password.trim(),
    );
    await cred.user?.updateDisplayName(name.trim());
    displayName = name.trim();
    role = selectedRole;
    await upsertCurrentUser(forced: selectedRole);
    notifyListeners();
  }

  Future<void> updateProfile({required String name, required String newEmail}) async {
    displayName = name.trim();
    email = newEmail.trim();
    if (_auth.currentUser != null) {
      await _auth.currentUser!.updateDisplayName(displayName);
      await _db.collection('users').doc(_auth.currentUser!.uid).set({
        'name': displayName,
        'email': email,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await _audio.stop();
    await _auth.signOut();
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    navUserIndex = 0;
    navAdminIndex = 0;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await _prefs?.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> setMusic(bool value) async {
    musicEnabled = value;
    await _prefs?.setBool('musicEnabled', value);
    if (musicEnabled) {
      await _audio.play(AssetSource('audio/shape_of_my_heart.mp3'));
    } else {
      await _audio.stop();
    }
    notifyListeners();
  }

  void setUserTab(int index) {
    navUserIndex = index;
    notifyListeners();
  }

  void setAdminTab(int index) {
    navAdminIndex = index;
    notifyListeners();
  }

  // -------- Firestore (CRUD + streams) --------
  Stream<QuerySnapshot<Map<String, dynamic>>> modulesStream() =>
      _db.collection('modules').orderBy('order').snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> materialsStream(String moduleId) => _db
      .collection('modules')
      .doc(moduleId)
      .collection('materials')
      .orderBy('order')
      .snapshots();

  Future<void> upsertModule({
    String? moduleId,
    required String title,
    required String subtitle,
    required int order,
  }) async {
    final ref = moduleId == null ? _db.collection('modules').doc() : _db.collection('modules').doc(moduleId);
    await ref.set({
      'title': title,
      'subtitle': subtitle,
      'order': order,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteModule(String moduleId) => _db.collection('modules').doc(moduleId).delete();

  Future<void> upsertMaterial({
    required String moduleId,
    String? materialId,
    required String title,
    required String content,
    required String quizQuestion,
    required List<String> options,
    required int correctIndex,
    required int order,
  }) async {
    final ref = materialId == null
        ? _db.collection('modules').doc(moduleId).collection('materials').doc()
        : _db.collection('modules').doc(moduleId).collection('materials').doc(materialId);
    await ref.set({
      'title': title,
      'content': content,
      'quizQuestion': quizQuestion,
      'quizOptions': options,
      'quizCorrectIndex': correctIndex,
      'order': order,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteMaterial({required String moduleId, required String materialId}) =>
      _db.collection('modules').doc(moduleId).collection('materials').doc(materialId).delete();

  Stream<QuerySnapshot<Map<String, dynamic>>> rewardsStream() =>
      _db.collection('rewards').orderBy('points').snapshots();

  Future<void> upsertReward({
    String? rewardId,
    required String name,
    required int points,
    required int stock,
  }) async {
    final ref = rewardId == null ? _db.collection('rewards').doc() : _db.collection('rewards').doc(rewardId);
    await ref.set({
      'name': name,
      'points': points,
      'stock': stock,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteReward(String rewardId) => _db.collection('rewards').doc(rewardId).delete();

  Stream<QuerySnapshot<Map<String, dynamic>>> leaderboardStream() =>
      _db.collection('leaderboard').orderBy('score', descending: true).limit(50).snapshots();

  Future<void> submitQuiz({
    required String moduleId,
    required String materialId,
    required int selectedIndex,
    required int correctIndex,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final gain = selectedIndex == correctIndex ? 30 : 5;
    await _db.collection('quizResults').add({
      'userId': user.uid,
      'moduleId': moduleId,
      'materialId': materialId,
      'selectedIndex': selectedIndex,
      'correctIndex': correctIndex,
      'gain': gain,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _db.collection('leaderboard').doc(user.uid).set({
      'userId': user.uid,
      'name': displayName,
      'score': FieldValue.increment(gain),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> usersStream() =>
      _db.collection('users').orderBy('updatedAt', descending: true).snapshots();

  Future<void> deleteUserDoc(String uid) => _db.collection('users').doc(uid).delete();

  // Enhanced quiz functionality
  Future<void> startQuiz(String moduleId) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    // Create or update quiz session
    await _db.collection('quizSessions').doc(user.uid + '_' + moduleId).set({
      'userId': user.uid,
      'moduleId': moduleId,
      'currentQuestionIndex': 0,
      'lives': 3,
      'correctAnswers': 0,
      'points': 0,
      'completed': false,
      'startedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> answerQuestion({
    required String moduleId,
    required int questionIndex,
    required int selectedAnswer,
    required int correctAnswer,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    final sessionRef = _db.collection('quizSessions').doc(user.uid + '_' + moduleId);
    final sessionDoc = await sessionRef.get();
    
    if (!sessionDoc.exists) return;
    
    final sessionData = sessionDoc.data()!;
    int currentLives = sessionData['lives'] ?? 3;
    int correctAnswers = sessionData['correctAnswers'] ?? 0;
    int points = sessionData['points'] ?? 0;
    
    bool isCorrect = selectedAnswer == correctAnswer;
    
    if (isCorrect) {
      correctAnswers++;
      points += 10;
    } else {
      currentLives--;
    }
    
    bool isGameOver = currentLives <= 0;
    bool isCompleted = !isGameOver && questionIndex >= 9; // 10 questions (0-9)
    
    await sessionRef.update({
      'currentQuestionIndex': questionIndex + 1,
      'lives': currentLives,
      'correctAnswers': correctAnswers,
      'points': points,
      'completed': isCompleted,
      'gameOver': isGameOver,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    
    if (isCompleted || isGameOver) {
      await _completeQuiz(user.uid, moduleId, points, correctAnswers, currentLives, isCompleted);
    }
  }

  Future<void> _completeQuiz(String userId, String moduleId, int points, int correctAnswers, int livesRemaining, bool completed) async {
    // Save quiz result
    await _db.collection('quizResults').add({
      'userId': userId,
      'moduleId': moduleId,
      'totalQuestions': 10,
      'correctAnswers': correctAnswers,
      'points': points,
      'livesRemaining': livesRemaining,
      'completed': completed,
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    // Update leaderboard
    await _db.collection('leaderboard').doc(userId).set({
      'userId': userId,
      'name': displayName,
      'score': FieldValue.increment(points),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    
    // Update user stats
    await _db.collection('users').doc(userId).update({
      'totalPoints': FieldValue.increment(points),
      'quizzesCompleted': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> seedDemoLearningContent() async {
    final templates = [
      ('Pengetahuan Dasar Lalu Lintas', 'Konsep rambu, marka, dan perilaku aman.'),
      ('Rambu Lalu Lintas & Marka Jalan', 'Rambu larangan, perintah, dan penunjuk.'),
      ('Prioritas & Persimpangan', 'Aturan prioritas kendaraan di konflik jalur.'),
      ('Kondisi/Cuaca Khusus', 'Teknik aman saat hujan, malam, dan kabut.'),
      ('Keselamatan Berkendara', 'Defensive driving dan manajemen risiko.'),
      ('Hukum & Sanksi', 'Pelanggaran, denda, serta etika hukum berkendara.'),
      ('Etika Berkendara & Komunitas', 'Sikap saling menghormati dan budaya tertib.'),
    ];
    
    for (var moduleIdx = 0; moduleIdx < templates.length; moduleIdx++) {
      final module = templates[moduleIdx];
      final moduleRef = _db.collection('modules').doc('module_$moduleIdx');
      await moduleRef.set({
        'title': module.$1,
        'subtitle': module.$2,
        'order': moduleIdx,
        'updatedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      // Create materials with different statuses
      final statuses = [0, 1, 2, 0, 1]; // Mix of notStarted, inProgress, completed
      for (var materialIdx = 0; materialIdx < 5; materialIdx++) {
        final materialRef = moduleRef.collection('materials').doc('mat_${moduleIdx}_$materialIdx');
        await materialRef.set({
          'moduleId': 'module_$moduleIdx',
          'title': 'Materi ${materialIdx + 1}',
          'content': 'Pembahasan praktis ${module.$1.toLowerCase()} bagian ${materialIdx + 1}. Ini adalah konten pembelajaran yang komprehensif mengenai ${module.$1.toLowerCase()}.',
          'status': statuses[materialIdx],
          'order': materialIdx,
          'updatedAt': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        
        // Create quiz questions for each material
        for (var quizIdx = 0; quizIdx < 2; quizIdx++) {
          await materialRef.collection('quizzes').doc('quiz_${materialIdx}_$quizIdx').set({
            'moduleId': 'module_$moduleIdx',
            'materialId': 'mat_${moduleIdx}_$materialIdx',
            'question': 'Pertanyaan ${quizIdx + 1}: Apa yang harus dilakukan saat ${module.$1.toLowerCase()}?',
            'options': [
              'Patuhi rambu lalu lintas dengan benar',
              'Laju kendaraan sesuai batas maksimal',
              'Berhenti di garis berhenti saat lampu merah',
              'Semua jawaban benar',
            ],
            'correctAnswerIndex': 3,
            'order': quizIdx,
            'updatedAt': FieldValue.serverTimestamp(),
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }
    }
  }

  Future<void> seedDummyLeaderboard() async {
    final random = Random();
    final names = [
      'Andi Wijaya', 'Siti Nurhaliza', 'Budi Santoso', 'Dewi Lestari',
      'Eko Prasetyo', 'Fitri Handayani', 'Gunawan Wijaya', 'Hana Permata',
      'Irfan Hakim', 'Julia Rahman'
    ];
    
    for (var i = 0; i < names.length; i++) {
      await _db.collection('leaderboard').doc('dummy_user_$i').set({
        'userId': 'dummy_user_$i',
        'name': names[i],
        'score': 100 + random.nextInt(900), // Random score between 100-1000
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> seedDummyRewards() async {
    final rewards = [
      ('Voucher Belanja 50K', 'Voucher belanja senilai Rp 50.000', 500, 10),
      ('Voucher Makan 25K', 'Voucher makan senilai Rp 25.000', 250, 20),
      ('Stiker DILAJU', 'Stiker eksklusif DILAJU', 100, 50),
      ('Tote Bag DILAJU', 'Tas belanja eco-friendly DILAJU', 300, 15),
      ('Topi DILAJU', 'Topi baseball DILAJU', 400, 12),
    ];
    
    for (var i = 0; i < rewards.length; i++) {
      final reward = rewards[i];
      await _db.collection('rewards').doc('reward_$i').set({
        'name': reward.$1,
        'description': reward.$2,
        'points': reward.$3,
        'stock': reward.$4,
        'imageUrl': 'assets/reward_$i.png',
        'updatedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> seedAllDummyData() async {
    await seedDemoLearningContent();
    await seedDummyLeaderboard();
    await seedDummyRewards();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _audio.dispose();
    super.dispose();
  }
}

