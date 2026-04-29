import 'package:flutter/material.dart';

void main() {
  runApp(const Placeholder());
}
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(const DualAppRoot());
}

enum AppRole { user, admin }

class DualAppRoot extends StatefulWidget {
  const DualAppRoot({super.key, this.forcedRole});
  final AppRole? forcedRole;

  @override
  State<DualAppRoot> createState() => _DualAppRootState();
}

class _DualAppRootState extends State<DualAppRoot> {
  final AppController _controller = AppController();

  @override
  void initState() {
    super.initState();
    _controller.bootstrap(widget.forcedRole);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return InheritedController(
          controller: _controller,
          child: MaterialApp(
            title: 'DILAJU',
            debugShowCheckedModeBanner: false,
            themeMode: _controller.darkMode ? ThemeMode.dark : ThemeMode.light,
            theme: _buildTheme(false),
            darkTheme: _buildTheme(true),
            home: const SplashGate(),
          ),
        );
      },
    );
  }
}

ThemeData _buildTheme(bool dark) {
  const primary = Color(0xFF16AFE8);
  final scheme = ColorScheme.fromSeed(
    brightness: dark ? Brightness.dark : Brightness.light,
    seedColor: primary,
    primary: primary,
    secondary: const Color(0xFF2E61F6),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF0D1825) : const Color(0xFFF1F5FB),
    textTheme: GoogleFonts.poppinsTextTheme(),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xFF12253A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 1.2,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF12253A) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dark ? const Color(0xFF27405A) : const Color(0xFFD7E2F1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dark ? const Color(0xFF27405A) : const Color(0xFFD7E2F1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primary, width: 1.4),
      ),
    ),
  );
}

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
  final AudioPlayer _audioPlayer = AudioPlayer();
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
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    if (musicEnabled) {
      await _audioPlayer.play(AssetSource('audio/shape_of_my_heart.mp3'));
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
    final account = await GoogleSignIn(scopes: ['email', 'profile']).signIn();
    if (account == null) return;
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    await _auth.signInWithCredential(credential);
    displayName = account.displayName ?? 'User DILAJU';
    role = selectedRole;
    await upsertCurrentUser(forced: selectedRole);
    notifyListeners();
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
    await _audioPlayer.stop();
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
      await _audioPlayer.play(AssetSource('audio/shape_of_my_heart.mp3'));
    } else {
      await _audioPlayer.stop();
    }
    notifyListeners();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> modulesStream() {
    return _db.collection('modules').orderBy('order').snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> materialsStream(String moduleId) {
    return _db.collection('modules').doc(moduleId).collection('materials').orderBy('order').snapshots();
  }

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

  Future<void> deleteModule(String moduleId) async {
    await _db.collection('modules').doc(moduleId).delete();
  }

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

  Future<void> deleteMaterial({required String moduleId, required String materialId}) async {
    await _db.collection('modules').doc(moduleId).collection('materials').doc(materialId).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> rewardsStream() {
    return _db.collection('rewards').orderBy('points').snapshots();
  }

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

  Future<void> deleteReward(String rewardId) async {
    await _db.collection('rewards').doc(rewardId).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> leaderboardStream() {
    return _db.collection('leaderboard').orderBy('score', descending: true).limit(50).snapshots();
  }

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

  Stream<QuerySnapshot<Map<String, dynamic>>> usersStream() {
    return _db.collection('users').orderBy('updatedAt', descending: true).snapshots();
  }

  Future<void> deleteUserDoc(String uid) async {
    await _db.collection('users').doc(uid).delete();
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
      }, SetOptions(merge: true));
      for (var materialIdx = 0; materialIdx < 5; materialIdx++) {
        await moduleRef.collection('materials').doc('mat_${moduleIdx}_$materialIdx').set({
          'title': 'Materi ${materialIdx + 1}',
          'content': 'Pembahasan praktis ${module.$1.toLowerCase()} bagian ${materialIdx + 1}.',
          'quizQuestion': 'Apa tindakan paling aman untuk skenario materi ${materialIdx + 1}?',
          'quizOptions': [
            'Patuhi rambu, jaga jarak, perhatikan lingkungan',
            'Laju stabil dan abaikan kondisi sekitar',
            'Ambil keputusan cepat tanpa observasi',
            'Prioritaskan kendaraan sendiri',
          ],
          'quizCorrectIndex': 0,
          'order': materialIdx,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1500), _continue);
  }

  void _continue() {
    if (!mounted) return;
    final app = InheritedController.of(context);
    final target = app.loggedIn
        ? (app.role == AppRole.admin ? const AdminShell() : const UserShell())
        : const AuthScreen();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => target));
  }

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    final logo = app.role == AppRole.admin ? 'DILAMIN' : 'DILAJU';
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(logo, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w800, color: Color(0xFF14AFE8))),
            const SizedBox(height: 18),
            const Text('Sabar ya, lagi loading...'),
            const SizedBox(height: 8),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [_Dot(), _Dot(), _Dot()]),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      decoration: const BoxDecoration(color: Color(0xFF30B4E8), shape: BoxShape.circle),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = false;
  bool loading = false;
  AppRole selectedRole = AppRole.user;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  Future<void> _submit() async {
    final app = InheritedController.of(context);
    if (_email.text.trim().isEmpty || _password.text.trim().isEmpty) return;
    setState(() => loading = true);
    try {
      if (register) {
        await app.signUpEmail(
          name: _name.text.trim().isEmpty ? 'User DILAJU' : _name.text,
          userEmail: _email.text,
          password: _password.text,
          selectedRole: selectedRole,
        );
      } else {
        await app.signInEmail(userEmail: _email.text, password: _password.text, selectedRole: selectedRole);
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => selectedRole == AppRole.admin ? const AdminShell() : const UserShell()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal login: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _google() async {
    final app = InheritedController.of(context);
    setState(() => loading = true);
    try {
      await app.signInGoogle(selectedRole);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => selectedRole == AppRole.admin ? const AdminShell() : const UserShell()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Google Sign-In gagal: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 18),
              const Text('DILAJU / DILAMIN',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF14AFE8))),
              const SizedBox(height: 18),
              Text(register ? 'BUAT AKUN' : 'LOGIN',
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Color(0xFF14AFE8))),
              const SizedBox(height: 24),
              SegmentedButton<AppRole>(
                segments: const [
                  ButtonSegment(value: AppRole.user, label: Text('DILAJU User')),
                  ButtonSegment(value: AppRole.admin, label: Text('DILAMIN Admin')),
                ],
                selected: {selectedRole},
                onSelectionChanged: (set) => setState(() => selectedRole = set.first),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: loading ? null : _google,
                icon: const Icon(Icons.g_mobiledata, size: 24),
                label: const Text('Google'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE34F3D)),
              ),
              const SizedBox(height: 16),
              if (register) TextField(controller: _name, decoration: const InputDecoration(hintText: 'Nama')),
              if (register) const SizedBox(height: 12),
              TextField(controller: _email, decoration: const InputDecoration(hintText: 'Email')),
              const SizedBox(height: 12),
              TextField(controller: _password, obscureText: true, decoration: const InputDecoration(hintText: 'Password')),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(loading ? 'Proses...' : register ? 'Daftar' : 'Login'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => setState(() => register = !register),
                child: Text(register ? 'Sudah punya akun? Login' : 'Belum punya akun? Daftar'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class UserShell extends StatelessWidget {
  const UserShell({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    final screens = [const UserHomeScreen(), const LeaderboardScreen(), const ProfileScreen()];
    return Scaffold(
      body: screens[app.navUserIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.navUserIndex,
        onDestinationSelected: (index) {
          app.navUserIndex = index;
          app.notifyListeners();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Rank'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF13AFE8), Color(0xFF2E61F6)])),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Halo, ${app.displayName}!', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
              const Text('Sudah siap belajar?', style: TextStyle(color: Colors.white70)),
            ]),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: app.modulesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Center(child: Text('Belum ada modul. Tambahkan dari DILAMIN.'));
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final module = docs[i];
                    final data = module.data();
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        title: Text((data['title'] as String?) ?? 'Modul', style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text((data['subtitle'] as String?) ?? '-'),
                        leading: CircleAvatar(backgroundColor: const Color(0x2214AFE8), child: Text('${i + 1}')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ModuleScreen(
                              moduleId: module.id,
                              moduleTitle: (data['title'] as String?) ?? 'Modul',
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key, required this.moduleId, required this.moduleTitle});
  final String moduleId;
  final String moduleTitle;

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(moduleTitle)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.materialsStream(moduleId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('Belum ada materi di modul ini.'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final material = docs[i];
              final data = material.data();
              return Card(
                child: ListTile(
                  title: Text((data['title'] as String?) ?? 'Materi'),
                  subtitle: Text((data['content'] as String?) ?? ''),
                  trailing: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          moduleId: moduleId,
                          materialId: material.id,
                          question: (data['quizQuestion'] as String?) ?? 'Soal belum tersedia',
                          options: List<String>.from((data['quizOptions'] as List?) ?? const <String>['-', '-', '-', '-']),
                          correctIndex: (data['quizCorrectIndex'] as int?) ?? 0,
                        ),
                      ),
                    ),
                    child: const Text('Quiz'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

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
                    border: Border.all(color: selected == index ? const Color(0xFF14AFE8) : Colors.black26),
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

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.leaderboardStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Leaderboard', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...docs.asMap().entries.map((entry) {
                final rank = entry.key + 1;
                final data = entry.value.data();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('$rank')),
                    title: Text((data['name'] as String?) ?? 'User'),
                    subtitle: Text('${(data['score'] as num?)?.toInt() ?? 0} pts'),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  Text(app.email),
                ],
              ),
            ),
          ),
          ListTile(
            title: const Text('Edit Profile'),
            leading: const Icon(Icons.edit_outlined),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfileScreen())),
          ),
          ListTile(
            title: const Text('Pengaturan'),
            leading: const Icon(Icons.settings_outlined),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () async {
              await app.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          )
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _filled = false;

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    if (!_filled) {
      _name.text = app.displayName;
      _email.text = app.email;
      _filled = true;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _name, decoration: const InputDecoration(hintText: 'Nama')),
            const SizedBox(height: 12),
            TextField(controller: _email, decoration: const InputDecoration(hintText: 'Email')),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await app.updateProfile(name: _name.text, newEmail: _email.text);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(value: app.darkMode, title: const Text('Dark Mode'), onChanged: app.setDarkMode),
          SwitchListTile(
            value: app.musicEnabled,
            title: const Text('Music Activity (default OFF)'),
            subtitle: const Text('Shape of My Heart - Backstreet Boys'),
            onChanged: app.setMusic,
          ),
          const ListTile(title: Text('Notifikasi'), subtitle: Text('Pengingat belajar, update reward, dan keamanan akun')),
          const ListTile(title: Text('Privasi & Data'), subtitle: Text('Manajemen data akun, sesi aktif, dan kebijakan akses')),
        ],
      ),
    );
  }
}

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    final pages = [const AdminEdukasiScreen(), const AdminHadiahScreen(), const AdminUsersScreen(), const ProfileScreen()];
    return Scaffold(
      body: pages[app.navAdminIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.navAdminIndex,
        onDestinationSelected: (idx) {
          app.navAdminIndex = idx;
          app.notifyListeners();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Edukasi'),
          NavigationDestination(icon: Icon(Icons.card_giftcard_outlined), label: 'Hadiah'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'User'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}

class AdminEdukasiScreen extends StatelessWidget {
  const AdminEdukasiScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF13AFE8), Color(0xFF2E61F6)])),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Admin Edukasi Dashboard',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await app.seedDemoLearningContent();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Data demo 7 modul + materi + quiz berhasil dibuat')),
                      );
                    }
                  },
                  icon: const Icon(Icons.auto_awesome, color: Colors.white),
                  label: const Text('Generate Data Demo Cepat', style: TextStyle(color: Colors.white)),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white70)),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: app.modulesStream(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length + 1,
                  itemBuilder: (_, i) {
                    if (i == docs.length) {
                      return ElevatedButton.icon(
                        onPressed: () => _showModuleDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Kategori Baru'),
                      );
                    }
                    final module = docs[i];
                    final data = module.data();
                    return Card(
                      child: ListTile(
                        title: Text((data['title'] as String?) ?? 'Modul'),
                        subtitle: Text((data['subtitle'] as String?) ?? ''),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.list_alt),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AdminMaterialScreen(
                                    moduleId: module.id,
                                    moduleTitle: (data['title'] as String?) ?? 'Modul',
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _showModuleDialog(
                                context,
                                moduleId: module.id,
                                title: (data['title'] as String?) ?? '',
                                subtitle: (data['subtitle'] as String?) ?? '',
                                order: (data['order'] as int?) ?? i,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => app.deleteModule(module.id),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showModuleDialog(
    BuildContext context, {
    String? moduleId,
    String title = '',
    String subtitle = '',
    int order = 0,
  }) async {
    final app = InheritedController.of(context);
    final titleCtrl = TextEditingController(text: title);
    final subCtrl = TextEditingController(text: subtitle);
    final orderCtrl = TextEditingController(text: '$order');
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(moduleId == null ? 'Tambah Modul' : 'Edit Modul'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Judul')),
            const SizedBox(height: 8),
            TextField(controller: subCtrl, decoration: const InputDecoration(hintText: 'Deskripsi singkat')),
            const SizedBox(height: 8),
            TextField(controller: orderCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Urutan')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              await app.upsertModule(
                moduleId: moduleId,
                title: titleCtrl.text,
                subtitle: subCtrl.text,
                order: int.tryParse(orderCtrl.text) ?? 0,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class AdminMaterialScreen extends StatelessWidget {
  const AdminMaterialScreen({super.key, required this.moduleId, required this.moduleTitle});
  final String moduleId;
  final String moduleTitle;

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(moduleTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMaterialDialog(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.materialsStream(moduleId),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final material = docs[i];
              final data = material.data();
              return Card(
                child: ListTile(
                  title: Text((data['title'] as String?) ?? 'Materi'),
                  subtitle: Text((data['quizQuestion'] as String?) ?? '-'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showMaterialDialog(
                          context,
                          materialId: material.id,
                          title: (data['title'] as String?) ?? '',
                          content: (data['content'] as String?) ?? '',
                          quizQuestion: (data['quizQuestion'] as String?) ?? '',
                          options: List<String>.from((data['quizOptions'] as List?) ?? const <String>['', '', '', '']),
                          correctIndex: (data['quizCorrectIndex'] as int?) ?? 0,
                          order: (data['order'] as int?) ?? i,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => app.deleteMaterial(moduleId: moduleId, materialId: material.id),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showMaterialDialog(
    BuildContext context, {
    String? materialId,
    String title = '',
    String content = '',
    String quizQuestion = '',
    List<String>? options,
    int correctIndex = 0,
    int order = 0,
  }) async {
    final app = InheritedController.of(context);
    final titleCtrl = TextEditingController(text: title);
    final contentCtrl = TextEditingController(text: content);
    final questionCtrl = TextEditingController(text: quizQuestion);
    final optionCtrls = List.generate(4, (i) => TextEditingController(text: options != null && i < options.length ? options[i] : ''));
    int selectedCorrect = correctIndex;
    final orderCtrl = TextEditingController(text: '$order');

    await showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(materialId == null ? 'Tambah Materi + Quiz' : 'Edit Materi + Quiz'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Judul Materi')),
                const SizedBox(height: 8),
                TextField(controller: contentCtrl, minLines: 2, maxLines: 4, decoration: const InputDecoration(hintText: 'Isi Materi')),
                const SizedBox(height: 8),
                TextField(controller: questionCtrl, decoration: const InputDecoration(hintText: 'Pertanyaan Quiz')),
                const SizedBox(height: 8),
                for (var i = 0; i < 4; i++) ...[
                  Row(
                    children: [
                      Radio<int>(
                        value: i,
                        groupValue: selectedCorrect,
                        onChanged: (v) => setState(() => selectedCorrect = v ?? 0),
                      ),
                      Expanded(child: TextField(controller: optionCtrls[i], decoration: InputDecoration(hintText: 'Opsi ${i + 1}'))),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
                TextField(controller: orderCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Urutan')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                await app.upsertMaterial(
                  moduleId: moduleId,
                  materialId: materialId,
                  title: titleCtrl.text.trim(),
                  content: contentCtrl.text.trim(),
                  quizQuestion: questionCtrl.text.trim(),
                  options: optionCtrls.map((c) => c.text.trim()).toList(),
                  correctIndex: selectedCorrect,
                  order: int.tryParse(orderCtrl.text) ?? 0,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminHadiahScreen extends StatelessWidget {
  const AdminHadiahScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: Scaffold(
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: app.rewardsStream(),
          builder: (_, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snapshot.data!.docs;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length + 1,
              itemBuilder: (_, i) {
                if (i == docs.length) {
                  return ElevatedButton.icon(
                    onPressed: () => _rewardDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Hadiah'),
                  );
                }
                final reward = docs[i];
                final data = reward.data();
                return Card(
                  child: ListTile(
                    title: Text((data['name'] as String?) ?? 'Reward'),
                    subtitle: Text('${data['points']} poin • Stok ${data['stock']}'),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _rewardDialog(
                            context,
                            rewardId: reward.id,
                            name: (data['name'] as String?) ?? '',
                            points: (data['points'] as num?)?.toInt() ?? 0,
                            stock: (data['stock'] as num?)?.toInt() ?? 0,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => app.deleteReward(reward.id),
                        )
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _rewardDialog(
    BuildContext context, {
    String? rewardId,
    String name = '',
    int points = 0,
    int stock = 0,
  }) async {
    final app = InheritedController.of(context);
    final nameCtrl = TextEditingController(text: name);
    final pointsCtrl = TextEditingController(text: '$points');
    final stockCtrl = TextEditingController(text: '$stock');
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(rewardId == null ? 'Tambah Hadiah' : 'Edit Hadiah'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'Nama hadiah')),
            const SizedBox(height: 8),
            TextField(controller: pointsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Poin')),
            const SizedBox(height: 8),
            TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Stok')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              await app.upsertReward(
                rewardId: rewardId,
                name: nameCtrl.text.trim(),
                points: int.tryParse(pointsCtrl.text) ?? 0,
                stock: int.tryParse(stockCtrl.text) ?? 0,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.usersStream(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Kelola User', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...docs.map((doc) {
                final data = doc.data();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(((data['name'] as String?) ?? 'U').substring(0, 1).toUpperCase())),
                    title: Text((data['name'] as String?) ?? '-'),
                    subtitle: Text((data['email'] as String?) ?? '-'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => app.deleteUserDoc(doc.id),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(const DualAppRoot());
}

enum AppRole { user, admin }

class DualAppRoot extends StatefulWidget {
  const DualAppRoot({super.key, this.forcedRole});
  final AppRole? forcedRole;

  @override
  State<DualAppRoot> createState() => _DualAppRootState();
}

class _DualAppRootState extends State<DualAppRoot> {
  final AppController _controller = AppController();

  @override
  void initState() {
    super.initState();
    _controller.bootstrap(widget.forcedRole);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return InheritedController(
          controller: _controller,
          child: MaterialApp(
            title: 'DILAJU',
            debugShowCheckedModeBanner: false,
            themeMode: _controller.darkMode ? ThemeMode.dark : ThemeMode.light,
            theme: _buildTheme(false),
            darkTheme: _buildTheme(true),
            home: const SplashGate(),
          ),
        );
      },
    );
  }
}

ThemeData _buildTheme(bool dark) {
  const primary = Color(0xFF16AFE8);
  final scheme = ColorScheme.fromSeed(
    brightness: dark ? Brightness.dark : Brightness.light,
    seedColor: primary,
    primary: primary,
    secondary: const Color(0xFF2E61F6),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF0D1825) : const Color(0xFFF1F5FB),
    textTheme: GoogleFonts.poppinsTextTheme(),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xFF12253A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 1.2,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF12253A) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dark ? const Color(0xFF27405A) : const Color(0xFFD7E2F1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dark ? const Color(0xFF27405A) : const Color(0xFFD7E2F1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primary, width: 1.4),
      ),
    ),
  );
}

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
  final AudioPlayer _audioPlayer = AudioPlayer();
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
    await _initMusic();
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
        final roleValue = (data['role'] as String?) ?? role.name;
        role = roleValue == 'admin' ? AppRole.admin : AppRole.user;
      } else {
        await upsertCurrentUser();
      }
    } catch (_) {}
  }

  Future<void> upsertCurrentUser({AppRole? forced}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final roleToStore = forced ?? role;
    await _db.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': displayName,
      'email': user.email,
      'photoUrl': user.photoURL,
      'role': roleToStore.name,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    role = roleToStore;
    await _prefs?.setInt('roleIndex', role.index);
  }

  Future<void> signInGoogle(AppRole selectedRole) async {
    final google = GoogleSignIn(scopes: ['email', 'profile']);
    final account = await google.signIn();
    if (account == null) return;
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    await _auth.signInWithCredential(credential);
    displayName = account.displayName ?? 'User DILAJU';
    role = selectedRole;
    await upsertCurrentUser(forced: selectedRole);
    notifyListeners();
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

  Future<void> logout() async {
    await _audioPlayer.stop();
    await _auth.signOut();
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    navUserIndex = 0;
    navAdminIndex = 0;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String newEmail,
  }) async {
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

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await _prefs?.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> _initMusic() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    if (musicEnabled) {
      await _audioPlayer.play(AssetSource('audio/shape_of_my_heart.mp3'));
    }
  }

  Future<void> setMusic(bool value) async {
    musicEnabled = value;
    await _prefs?.setBool('musicEnabled', value);
    if (musicEnabled) {
      await _audioPlayer.play(AssetSource('audio/shape_of_my_heart.mp3'));
    } else {
      await _audioPlayer.stop();
    }
    notifyListeners();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> modulesStream() {
    return _db.collection('modules').orderBy('order').snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> materialsStream(String moduleId) {
    return _db
        .collection('modules')
        .doc(moduleId)
        .collection('materials')
        .orderBy('order')
        .snapshots();
  }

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

  Future<void> deleteModule(String moduleId) async {
    await _db.collection('modules').doc(moduleId).delete();
  }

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

  Future<void> deleteMaterial({
    required String moduleId,
    required String materialId,
  }) async {
    await _db.collection('modules').doc(moduleId).collection('materials').doc(materialId).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> rewardsStream() {
    return _db.collection('rewards').orderBy('points').snapshots();
  }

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

  Future<void> deleteReward(String rewardId) async {
    await _db.collection('rewards').doc(rewardId).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> leaderboardStream() {
    return _db.collection('leaderboard').orderBy('score', descending: true).limit(50).snapshots();
  }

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

  Stream<QuerySnapshot<Map<String, dynamic>>> usersStream() {
    return _db.collection('users').orderBy('updatedAt', descending: true).snapshots();
  }

  Future<void> deleteUserDoc(String uid) async {
    await _db.collection('users').doc(uid).delete();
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
      }, SetOptions(merge: true));
      for (var materialIdx = 0; materialIdx < 5; materialIdx++) {
        await moduleRef.collection('materials').doc('mat_${moduleIdx}_$materialIdx').set({
          'title': 'Materi ${materialIdx + 1}',
          'content': 'Pembahasan praktis ${module.$1.toLowerCase()} bagian ${materialIdx + 1}.',
          'quizQuestion': 'Apa tindakan paling aman untuk skenario materi ${materialIdx + 1}?',
          'quizOptions': [
            'Patuhi rambu, jaga jarak, perhatikan lingkungan',
            'Laju stabil dan abaikan kondisi sekitar',
            'Ambil keputusan cepat tanpa observasi',
            'Prioritaskan kendaraan sendiri',
          ],
          'quizCorrectIndex': 0,
          'order': materialIdx,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1500), _continue);
  }

  void _continue() {
    if (!mounted) return;
    final app = InheritedController.of(context);
    final target = app.loggedIn
        ? (app.role == AppRole.admin ? const AdminShell() : const UserShell())
        : const AuthScreen();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => target));
  }

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    final logo = app.role == AppRole.admin ? 'DILAMIN' : 'DILAJU';
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(logo, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w800, color: Color(0xFF14AFE8))),
            const SizedBox(height: 18),
            const Text('Sabar ya, lagi loading...'),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Dot(),
                _Dot(),
                _Dot(),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      decoration: const BoxDecoration(color: Color(0xFF30B4E8), shape: BoxShape.circle),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = false;
  bool loading = false;
  AppRole selectedRole = AppRole.user;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  Future<void> _submit() async {
    final app = InheritedController.of(context);
    if (_email.text.trim().isEmpty || _password.text.trim().isEmpty) return;
    setState(() => loading = true);
    try {
      if (register) {
        await app.signUpEmail(
          name: _name.text.trim().isEmpty ? 'User DILAJU' : _name.text,
          userEmail: _email.text,
          password: _password.text,
          selectedRole: selectedRole,
        );
      } else {
        await app.signInEmail(
          userEmail: _email.text,
          password: _password.text,
          selectedRole: selectedRole,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => selectedRole == AppRole.admin ? const AdminShell() : const UserShell()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal login: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _google() async {
    final app = InheritedController.of(context);
    setState(() => loading = true);
    try {
      await app.signInGoogle(selectedRole);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => selectedRole == AppRole.admin ? const AdminShell() : const UserShell()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Google Sign-In gagal: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 18),
              Text(app.role == AppRole.admin ? 'DILAMIN' : 'DILAJU',
                  style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: Color(0xFF14AFE8))),
              const SizedBox(height: 18),
              Text(register ? 'BUAT AKUN' : 'LOGIN',
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Color(0xFF14AFE8))),
              const SizedBox(height: 24),
              SegmentedButton<AppRole>(
                segments: const [
                  ButtonSegment(value: AppRole.user, label: Text('DILAJU User')),
                  ButtonSegment(value: AppRole.admin, label: Text('DILAMIN Admin')),
                ],
                selected: {selectedRole},
                onSelectionChanged: (set) => setState(() => selectedRole = set.first),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: loading ? null : _google,
                icon: const Icon(Icons.g_mobiledata, size: 24),
                label: const Text('Google'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE34F3D)),
              ),
              const SizedBox(height: 16),
              if (register)
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(hintText: 'Nama'),
                ),
              if (register) const SizedBox(height: 12),
              TextField(controller: _email, decoration: const InputDecoration(hintText: 'Email')),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Password'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(loading ? 'Proses...' : register ? 'Daftar' : 'Login'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => setState(() => register = !register),
                child: Text(register ? 'Sudah punya akun? Login' : 'Belum punya akun? Daftar'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class UserShell extends StatelessWidget {
  const UserShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    final screens = [const UserHomeScreen(), const LeaderboardScreen(), const ProfileScreen()];
    return Scaffold(
      body: screens[app.navUserIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.navUserIndex,
        onDestinationSelected: (index) {
          app.navUserIndex = index;
          app.notifyListeners();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Rank'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF13AFE8), Color(0xFF2E61F6)]),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Halo, ${app.displayName}!', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
              const Text('Sudah siap belajar?', style: TextStyle(color: Colors.white70)),
            ]),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: app.modulesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('Belum ada modul. Tambahkan dari DILAMIN.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final module = docs[i];
                    final data = module.data();
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        title: Text((data['title'] as String?) ?? 'Modul', style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text((data['subtitle'] as String?) ?? '-'),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0x2214AFE8),
                          child: Text('${i + 1}'),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ModuleScreen(
                              moduleId: module.id,
                              moduleTitle: (data['title'] as String?) ?? 'Modul',
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key, required this.moduleId, required this.moduleTitle});

  final String moduleId;
  final String moduleTitle;

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(moduleTitle)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.materialsStream(moduleId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('Belum ada materi di modul ini.'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final material = docs[i];
              final data = material.data();
              return Card(
                child: ListTile(
                  title: Text((data['title'] as String?) ?? 'Materi'),
                  subtitle: Text((data['content'] as String?) ?? ''),
                  trailing: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          moduleId: moduleId,
                          materialId: material.id,
                          question: (data['quizQuestion'] as String?) ?? 'Soal belum tersedia',
                          options: List<String>.from((data['quizOptions'] as List?) ?? const <String>['-', '-', '-', '-']),
                          correctIndex: (data['quizCorrectIndex'] as int?) ?? 0,
                        ),
                      ),
                    ),
                    child: const Text('Quiz'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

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

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.leaderboardStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Leaderboard', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...docs.asMap().entries.map((entry) {
                final rank = entry.key + 1;
                final data = entry.value.data();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('$rank')),
                    title: Text((data['name'] as String?) ?? 'User'),
                    subtitle: Text('${(data['score'] as num?)?.toInt() ?? 0} pts'),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  Text(app.email),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            title: const Text('Edit Profile'),
            leading: const Icon(Icons.edit_outlined),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfileScreen())),
          ),
          ListTile(
            title: const Text('Pengaturan'),
            leading: const Icon(Icons.settings_outlined),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () async {
              await app.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          )
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = InheritedController.of(context);
    _name.text = app.displayName;
    _email.text = app.email;
  }

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _name, decoration: const InputDecoration(hintText: 'Nama')),
            const SizedBox(height: 12),
            TextField(controller: _email, decoration: const InputDecoration(hintText: 'Email')),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await app.updateProfile(name: _name.text, newEmail: _email.text);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            value: app.darkMode,
            title: const Text('Dark Mode'),
            onChanged: app.setDarkMode,
          ),
          SwitchListTile(
            value: app.musicEnabled,
            title: const Text('Music Activity (default OFF)'),
            subtitle: const Text('Shape of My Heart - Backstreet Boys'),
            onChanged: app.setMusic,
          ),
          const ListTile(
            title: Text('Notifikasi'),
            subtitle: Text('Pengingat belajar, update reward, dan keamanan akun'),
          ),
          const ListTile(
            title: Text('Privasi & Data'),
            subtitle: Text('Manajemen data akun, sesi aktif, dan kebijakan akses'),
          ),
        ],
      ),
    );
  }
}

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    final pages = [const AdminEdukasiScreen(), const AdminHadiahScreen(), const AdminUsersScreen(), const ProfileScreen()];
    return Scaffold(
      body: pages[app.navAdminIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.navAdminIndex,
        onDestinationSelected: (idx) {
          app.navAdminIndex = idx;
          app.notifyListeners();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Edukasi'),
          NavigationDestination(icon: Icon(Icons.card_giftcard_outlined), label: 'Hadiah'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'User'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}

class AdminEdukasiScreen extends StatelessWidget {
  const AdminEdukasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF13AFE8), Color(0xFF2E61F6)]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Admin Edukasi Dashboard',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await app.seedDemoLearningContent();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Data demo 7 modul + materi + quiz berhasil dibuat')),
                      );
                    }
                  },
                  icon: const Icon(Icons.auto_awesome, color: Colors.white),
                  label: const Text('Generate Data Demo Cepat', style: TextStyle(color: Colors.white)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: app.modulesStream(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length + 1,
                  itemBuilder: (_, i) {
                    if (i == docs.length) {
                      return ElevatedButton.icon(
                        onPressed: () => _showModuleDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Kategori Baru'),
                      );
                    }
                    final module = docs[i];
                    final data = module.data();
                    return Card(
                      child: ListTile(
                        title: Text((data['title'] as String?) ?? 'Modul'),
                        subtitle: Text((data['subtitle'] as String?) ?? ''),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.list_alt),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AdminMaterialScreen(
                                    moduleId: module.id,
                                    moduleTitle: (data['title'] as String?) ?? 'Modul',
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _showModuleDialog(
                                context,
                                moduleId: module.id,
                                title: (data['title'] as String?) ?? '',
                                subtitle: (data['subtitle'] as String?) ?? '',
                                order: (data['order'] as int?) ?? i,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => app.deleteModule(module.id),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showModuleDialog(
    BuildContext context, {
    String? moduleId,
    String title = '',
    String subtitle = '',
    int order = 0,
  }) async {
    final app = InheritedController.of(context);
    final titleCtrl = TextEditingController(text: title);
    final subCtrl = TextEditingController(text: subtitle);
    final orderCtrl = TextEditingController(text: '$order');
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(moduleId == null ? 'Tambah Modul' : 'Edit Modul'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Judul')),
            const SizedBox(height: 8),
            TextField(controller: subCtrl, decoration: const InputDecoration(hintText: 'Deskripsi singkat')),
            const SizedBox(height: 8),
            TextField(controller: orderCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Urutan')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              await app.upsertModule(
                moduleId: moduleId,
                title: titleCtrl.text,
                subtitle: subCtrl.text,
                order: int.tryParse(orderCtrl.text) ?? 0,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class AdminMaterialScreen extends StatelessWidget {
  const AdminMaterialScreen({super.key, required this.moduleId, required this.moduleTitle});
  final String moduleId;
  final String moduleTitle;

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(moduleTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMaterialDialog(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.materialsStream(moduleId),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final material = docs[i];
              final data = material.data();
              return Card(
                child: ListTile(
                  title: Text((data['title'] as String?) ?? 'Materi'),
                  subtitle: Text((data['quizQuestion'] as String?) ?? '-'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showMaterialDialog(
                          context,
                          materialId: material.id,
                          title: (data['title'] as String?) ?? '',
                          content: (data['content'] as String?) ?? '',
                          quizQuestion: (data['quizQuestion'] as String?) ?? '',
                          options: List<String>.from((data['quizOptions'] as List?) ?? const <String>['', '', '', '']),
                          correctIndex: (data['quizCorrectIndex'] as int?) ?? 0,
                          order: (data['order'] as int?) ?? i,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => app.deleteMaterial(moduleId: moduleId, materialId: material.id),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showMaterialDialog(
    BuildContext context, {
    String? materialId,
    String title = '',
    String content = '',
    String quizQuestion = '',
    List<String>? options,
    int correctIndex = 0,
    int order = 0,
  }) async {
    final app = InheritedController.of(context);
    final titleCtrl = TextEditingController(text: title);
    final contentCtrl = TextEditingController(text: content);
    final questionCtrl = TextEditingController(text: quizQuestion);
    final optionCtrls = List.generate(
      4,
      (i) => TextEditingController(text: options != null && i < options.length ? options[i] : ''),
    );
    int selectedCorrect = correctIndex;
    final orderCtrl = TextEditingController(text: '$order');

    await showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(materialId == null ? 'Tambah Materi + Quiz' : 'Edit Materi + Quiz'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Judul Materi')),
                const SizedBox(height: 8),
                TextField(controller: contentCtrl, minLines: 2, maxLines: 4, decoration: const InputDecoration(hintText: 'Isi Materi')),
                const SizedBox(height: 8),
                TextField(controller: questionCtrl, decoration: const InputDecoration(hintText: 'Pertanyaan Quiz')),
                const SizedBox(height: 8),
                for (var i = 0; i < 4; i++) ...[
                  Row(
                    children: [
                      Radio<int>(
                        value: i,
                        groupValue: selectedCorrect,
                        onChanged: (v) => setState(() => selectedCorrect = v ?? 0),
                      ),
                      Expanded(
                        child: TextField(controller: optionCtrls[i], decoration: InputDecoration(hintText: 'Opsi ${i + 1}')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
                TextField(controller: orderCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Urutan')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                await app.upsertMaterial(
                  moduleId: moduleId,
                  materialId: materialId,
                  title: titleCtrl.text.trim(),
                  content: contentCtrl.text.trim(),
                  quizQuestion: questionCtrl.text.trim(),
                  options: optionCtrls.map((c) => c.text.trim()).toList(),
                  correctIndex: selectedCorrect,
                  order: int.tryParse(orderCtrl.text) ?? 0,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminHadiahScreen extends StatelessWidget {
  const AdminHadiahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: Scaffold(
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: app.rewardsStream(),
          builder: (_, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snapshot.data!.docs;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length + 1,
              itemBuilder: (_, i) {
                if (i == docs.length) {
                  return ElevatedButton.icon(
                    onPressed: () => _rewardDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Hadiah'),
                  );
                }
                final reward = docs[i];
                final data = reward.data();
                return Card(
                  child: ListTile(
                    title: Text((data['name'] as String?) ?? 'Reward'),
                    subtitle: Text('${data['points']} poin • Stok ${data['stock']}'),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _rewardDialog(
                            context,
                            rewardId: reward.id,
                            name: (data['name'] as String?) ?? '',
                            points: (data['points'] as num?)?.toInt() ?? 0,
                            stock: (data['stock'] as num?)?.toInt() ?? 0,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => app.deleteReward(reward.id),
                        )
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _rewardDialog(
    BuildContext context, {
    String? rewardId,
    String name = '',
    int points = 0,
    int stock = 0,
  }) async {
    final app = InheritedController.of(context);
    final nameCtrl = TextEditingController(text: name);
    final pointsCtrl = TextEditingController(text: '$points');
    final stockCtrl = TextEditingController(text: '$stock');
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(rewardId == null ? 'Tambah Hadiah' : 'Edit Hadiah'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'Nama hadiah')),
            const SizedBox(height: 8),
            TextField(controller: pointsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Poin')),
            const SizedBox(height: 8),
            TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Stok')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              await app.upsertReward(
                rewardId: rewardId,
                name: nameCtrl.text.trim(),
                points: int.tryParse(pointsCtrl.text) ?? 0,
                stock: int.tryParse(stockCtrl.text) ?? 0,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.usersStream(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Kelola User', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...docs.map((doc) {
                final data = doc.data();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(((data['name'] as String?) ?? 'U').substring(0, 1).toUpperCase())),
                    title: Text((data['name'] as String?) ?? '-'),
                    subtitle: Text((data['email'] as String?) ?? '-'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => app.deleteUserDoc(doc.id),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(const DualAppRoot());
}

enum AppRole { user, admin }

class DualAppRoot extends StatefulWidget {
  const DualAppRoot({super.key, this.forcedRole});
  final AppRole? forcedRole;

  @override
  State<DualAppRoot> createState() => _DualAppRootState();
}

class _DualAppRootState extends State<DualAppRoot> {
  final AppState _appState = AppState();

  @override
  void initState() {
    super.initState();
    _appState.bootstrap(widget.forcedRole);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) => MaterialApp(
        title: 'DILAJU_ANDROID',
        debugShowCheckedModeBanner: false,
        themeMode: _appState.darkMode ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          useMaterial3: true,
          textTheme: GoogleFonts.poppinsTextTheme(),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF14AFE8),
            primary: const Color(0xFF14AFE8),
            secondary: const Color(0xFF2E61F6),
            surface: const Color(0xFFF3F6FD),
          ),
          scaffoldBackgroundColor: const Color(0xFFF3F6FD),
          cardTheme: CardThemeData(
            elevation: 1,
            color: Colors.white,
            shadowColor: Colors.black.withValues(alpha: 0.08),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDEE6F7)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDEE6F7)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF14AFE8), width: 1.5),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF14AFE8),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
              textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: Color(0x2614AFE8),
            labelTextStyle: WidgetStatePropertyAll(
              TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
          colorScheme: ColorScheme.fromSeed(
            brightness: Brightness.dark,
            seedColor: const Color(0xFF2E61F6),
          ),
        ),
        builder: (context, child) => AppProvider(
          notifier: _appState,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class AppProvider extends InheritedNotifier<AppState> {
  const AppProvider({super.key, required super.child, required super.notifier});

  static AppState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppProvider>();
    if (provider == null || provider.notifier == null) {
      throw StateError('AppProvider tidak ditemukan');
    }
    return provider.notifier!;
  }
}

class AppState extends ChangeNotifier {
  AppRole role = AppRole.user;
  String userName = 'Guest';
  String email = '';
  int points = 90;
  bool darkMode = false;
  bool musicEnabled = false;
  final Set<String> completedMaterials = <String>{};
  final AudioPlayer _player = AudioPlayer();
  SharedPreferences? _prefs;

  final List<ModuleData> modules = List.generate(
    7,
    (moduleIdx) => ModuleData(
      id: 'mod_$moduleIdx',
      title: [
        'Pengetahuan Dasar Lalu Lintas',
        'Rambu Lalu Lintas & Marka Jalan',
        'Prioritas & Persimpangan',
        'Kondisi/Cuaca Khusus',
        'Keselamatan Berkendara',
        'Hukum & Sanksi',
        'Etika Berkendara & Komunitas',
      ][moduleIdx],
      description: [
        'Konsep dasar, fungsi rambu, dan kewaspadaan berkendara.',
        'Mengenali rambu wajib, larangan, peringatan, dan marka.',
        'Hak utama jalan, lampu lalu lintas, serta kondisi konflik.',
        'Teknik aman saat hujan, malam, dan visibilitas rendah.',
        'Jarak aman, defensive driving, dan mitigasi risiko.',
        'Aturan hukum, pelanggaran umum, serta konsekuensinya.',
        'Sikap profesional, empati, dan budaya berkendara baik.',
      ][moduleIdx],
      materials: List.generate(
        5,
        (materialIdx) => MaterialData(
          id: 'm_${moduleIdx}_$materialIdx',
          title: [
            'Pengantar',
            'Tujuan & Aturan',
            'Contoh Kasus',
            'Prinsip Aman',
            'Rangkuman',
          ][materialIdx],
          content:
              'Materi ${materialIdx + 1} untuk ${[
                'Pengetahuan Dasar',
                'Rambu & Marka',
                'Prioritas',
                'Kondisi Khusus',
                'Keselamatan',
                'Hukum',
                'Etika',
              ][moduleIdx]} disusun ringkas dan aplikatif.',
          quiz: QuizData(
            id: 'q_${moduleIdx}_$materialIdx',
            question: 'Apa keputusan berkendara paling aman pada skenario ini?',
            options: const [
              'Patuhi rambu, kurangi kecepatan, cek kondisi sekitar',
              'Tetap melaju dengan kecepatan sama',
              'Abaikan kondisi jalan karena jarak dekat',
              'Dahulukan kendaraan sendiri dalam semua kondisi',
            ],
            correctIndex: 0,
          ),
        ),
      ),
    ),
  );

  final List<RewardData> rewards = [
    RewardData(id: 'rw1', name: 'Kaos DILAJU Premium', points: 800, stock: 25),
    RewardData(id: 'rw2', name: 'Voucher GoPay Rp50.000', points: 500, stock: 50),
    RewardData(id: 'rw3', name: 'Voucher Indomaret Rp100.000', points: 1000, stock: 30),
    RewardData(id: 'rw4', name: 'Topi DILAJU', points: 600, stock: 15),
    RewardData(id: 'rw5', name: 'Tas Selempang DILAJU', points: 1200, stock: 10),
    RewardData(id: 'rw6', name: 'Paket Sembako Premium', points: 1500, stock: 20),
    RewardData(id: 'rw7', name: 'Helm Half Face', points: 2000, stock: 8),
    RewardData(id: 'rw8', name: 'Jaket Riding Eksklusif', points: 2500, stock: 5),
  ];

  final List<LeaderboardData> leaderboard = [
    LeaderboardData(name: 'Aulia', score: 420),
    LeaderboardData(name: 'Farras', score: 395),
    LeaderboardData(name: 'Nadia', score: 370),
  ];

  final List<UserData> users = [
    UserData(name: 'Aulia', email: 'aulia@mail.com', points: 420),
    UserData(name: 'Farras', email: 'farras@mail.com', points: 395),
    UserData(name: 'Nadia', email: 'nadia@mail.com', points: 370),
  ];

  Future<void> bootstrap(AppRole? forcedRole) async {
    _prefs = await SharedPreferences.getInstance();
    userName = _prefs?.getString('userName') ?? userName;
    email = _prefs?.getString('email') ?? email;
    points = _prefs?.getInt('points') ?? points;
    darkMode = _prefs?.getBool('darkMode') ?? darkMode;
    musicEnabled = _prefs?.getBool('musicEnabled') ?? false;
    role = forcedRole ?? AppRole.values[_prefs?.getInt('roleIndex') ?? 0];
    completedMaterials
      ..clear()
      ..addAll(_prefs?.getStringList('completedMaterials') ?? <String>[]);
    notifyListeners();
  }

  Future<void> _persist() async {
    if (_prefs == null) return;
    await _prefs!.setString('userName', userName);
    await _prefs!.setString('email', email);
    await _prefs!.setInt('points', points);
    await _prefs!.setBool('darkMode', darkMode);
    await _prefs!.setBool('musicEnabled', musicEnabled);
    await _prefs!.setInt('roleIndex', role.index);
    await _prefs!.setStringList('completedMaterials', completedMaterials.toList());
  }

  bool isModuleUnlocked(int index) {
    if (index == 0) return true;
    final previous = modules[index - 1];
    final done = previous.materials.where((m) => completedMaterials.contains(m.id)).length;
    return done >= max(1, previous.materials.length ~/ 2);
  }

  void login(String name, String userEmail, AppRole selectedRole) {
    userName = name;
    email = userEmail;
    role = selectedRole;
    _persist();
    notifyListeners();
  }

  Future<void> loginWithGoogle(AppRole selectedRole) async {
    try {
      final signIn = GoogleSignIn(scopes: ['email']);
      final account = await signIn.signIn();
      if (account == null) return;
      final authData = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: authData.accessToken,
        idToken: authData.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      login(account.displayName ?? 'Google User', account.email, selectedRole);
      await FirebaseFirestore.instance.collection('users').doc(account.email).set({
        'name': userName,
        'email': email,
        'role': role.name,
        'points': points,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      login('Google User', 'google@account.com', selectedRole);
    }
  }

  void updateProfile(String name, String userEmail) {
    userName = name;
    email = userEmail;
    _persist();
    notifyListeners();
  }

  Future<void> toggleMusic(bool value) async {
    musicEnabled = value;
    _persist();
    notifyListeners();
    if (value) {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('audio/shape_of_my_heart.mp3'));
    } else {
      await _player.stop();
    }
  }

  void setDarkMode(bool value) {
    darkMode = value;
    _persist();
    notifyListeners();
  }

  void submitQuiz(MaterialData material, int selectedIndex) {
    if (completedMaterials.contains(material.id)) return;
    final gain = selectedIndex == material.quiz.correctIndex ? 30 : 5;
    points += gain;
    completedMaterials.add(material.id);
    leaderboard.add(LeaderboardData(name: userName, score: points));
    leaderboard.sort((a, b) => b.score.compareTo(a.score));
    _persist();
    notifyListeners();
  }

  bool redeemReward(RewardData reward) {
    if (points < reward.points || reward.stock <= 0) return false;
    points -= reward.points;
    final idx = rewards.indexWhere((item) => item.id == reward.id);
    rewards[idx] = RewardData(
      id: reward.id,
      name: reward.name,
      points: reward.points,
      stock: reward.stock - 1,
    );
    _persist();
    notifyListeners();
    return true;
  }

  void addMaterial(String moduleId, MaterialData material) {
    modules.firstWhere((m) => m.id == moduleId).materials.add(material);
    notifyListeners();
  }

  void updateMaterial(String moduleId, MaterialData updated) {
    final list = modules.firstWhere((m) => m.id == moduleId).materials;
    final idx = list.indexWhere((m) => m.id == updated.id);
    if (idx >= 0) list[idx] = updated;
    notifyListeners();
  }

  void deleteMaterial(String moduleId, String materialId) {
    modules.firstWhere((m) => m.id == moduleId).materials.removeWhere((m) => m.id == materialId);
    notifyListeners();
  }

  void addReward(RewardData reward) {
    rewards.add(reward);
    notifyListeners();
  }

  void updateReward(RewardData reward) {
    final idx = rewards.indexWhere((r) => r.id == reward.id);
    if (idx >= 0) rewards[idx] = reward;
    notifyListeners();
  }

  void deleteReward(String rewardId) {
    rewards.removeWhere((r) => r.id == rewardId);
    notifyListeners();
  }

  void deleteUser(String userEmail) {
    users.removeWhere((u) => u.email == userEmail);
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await _player.stop();
    musicEnabled = false;
    role = AppRole.user;
    userName = 'Guest';
    email = '';
    await _persist();
    notifyListeners();
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF113A95), Color(0xFF2E61F6), Color(0xFF6B95FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shield_rounded, size: 84, color: Colors.white),
              SizedBox(height: 12),
              Text('DILAJU', style: TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Text('Drive Smart, Learn Fast', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool isRegister = false;
  bool loadingGoogle = false;
  AppRole selectedRole = AppRole.user;

  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 8))],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isRegister ? 'Register Akun' : 'Login Akun', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  const Text('DILAJU untuk user dan DILAMIN untuk admin.'),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama lengkap', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                      if (!v.contains('@') || !v.contains('.')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<AppRole>(
                    segments: const [
                      ButtonSegment(value: AppRole.user, label: Text('DILAJU User')),
                      ButtonSegment(value: AppRole.admin, label: Text('DILAMIN Admin')),
                    ],
                    selected: {selectedRole},
                    onSelectionChanged: (v) => setState(() => selectedRole = v.first),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      state.login(_nameCtrl.text.trim(), _emailCtrl.text.trim(), selectedRole);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
                    },
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    child: Text(isRegister ? 'Register' : 'Login'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: loadingGoogle
                        ? null
                        : () async {
                            setState(() => loadingGoogle = true);
                            await state.loginWithGoogle(selectedRole);
                            if (!mounted) return;
                            setState(() => loadingGoogle = false);
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
                          },
                    icon: const Icon(Icons.g_mobiledata),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    label: Text(loadingGoogle ? 'Memproses Google...' : 'Masuk dengan Google'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => isRegister = !isRegister),
                    child: Text(isRegister ? 'Sudah punya akun? Login' : 'Belum punya akun? Register'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    final pages = state.role == AppRole.user
        ? const [HomeUserScreen(), LeaderboardScreen(), ProfileScreen(), SettingsScreen()]
        : const [AdminDashboardScreen(), LeaderboardScreen(), ProfileScreen(), SettingsScreen()];
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (v) => setState(() => selectedIndex = v),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: state.role == AppRole.user ? 'Beranda' : 'Admin'),
          const NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: 'Leaderboard'),
          const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          const NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class HomeUserScreen extends StatelessWidget {
  const HomeUserScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2E61F6), Color(0xFF4D7DFF)]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Halo, ${state.userName}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Poin: ${state.points}', style: const TextStyle(color: Colors.white)),
            ]),
          ),
          const SizedBox(height: 16),
          const Text('7 Modul Pembelajaran', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...List.generate(state.modules.length, (i) => _ModuleCard(module: state.modules[i], unlocked: state.isModuleUnlocked(i))),
          const SizedBox(height: 12),
          const Text('Rewarding', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...state.rewards.map(
            (reward) => Card(
              child: ListTile(
                title: Text(reward.name),
                subtitle: Text('${reward.points} poin | Stok ${reward.stock}'),
                trailing: FilledButton(
                  onPressed: reward.stock > 0
                      ? () {
                          final ok = state.redeemReward(reward);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(ok ? 'Penukaran berhasil' : 'Poin/stock tidak cukup')),
                          );
                        }
                      : null,
                  child: const Text('Tukar'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module, required this.unlocked});
  final ModuleData module;
  final bool unlocked;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        enabled: unlocked,
        title: Text(module.title),
        subtitle: Text(unlocked ? module.description : 'Kunci, selesaikan modul sebelumnya'),
        trailing: Icon(unlocked ? Icons.arrow_forward_ios_rounded : Icons.lock_outline),
        onTap: unlocked ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => ModuleDetailScreen(module: module))) : null,
      ),
    );
  }
}

class ModuleDetailScreen extends StatelessWidget {
  const ModuleDetailScreen({super.key, required this.module});
  final ModuleData module;
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(module.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: module.materials.map((material) {
          final done = state.completedMaterials.contains(material.id);
          return Card(
            child: ListTile(
              title: Text(material.title),
              subtitle: Text(material.content),
              trailing: Icon(done ? Icons.check_circle : Icons.quiz, color: done ? Colors.green : null),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(material: material))),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.material});
  final MaterialData material;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int? selected;
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    final q = widget.material.quiz;
    return Scaffold(
      appBar: AppBar(title: Text('Quiz ${widget.material.title}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q.question, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...List.generate(q.options.length, (i) => RadioListTile<int>(value: i, groupValue: selected, title: Text(q.options[i]), onChanged: (v) => setState(() => selected = v))),
            const Spacer(),
            FilledButton(
              onPressed: selected == null
                  ? null
                  : () {
                      state.submitQuiz(widget.material, selected!);
                      showDialog<void>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Quiz selesai'),
                          content: const Text('Nilai tersimpan dan poin diperbarui.'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                Navigator.pop(context);
                              },
                              child: const Text('OK'),
                            )
                          ],
                        ),
                      );
                    },
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: const Text('Submit Jawaban'),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('DILAMIN Admin Panel', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _AdminMenu(title: 'CRUD Materi & Quiz', icon: Icons.menu_book, page: const AdminMaterialCrudScreen()),
          _AdminMenu(title: 'CRUD Rewarding', icon: Icons.card_giftcard, page: const AdminRewardCrudScreen()),
          _AdminMenu(title: 'Read/Delete User', icon: Icons.people_alt, page: const AdminUserManageScreen()),
        ],
      ),
    );
  }
}

class _AdminMenu extends StatelessWidget {
  const _AdminMenu({required this.title, required this.icon, required this.page});
  final String title;
  final IconData icon;
  final Widget page;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios_rounded),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}

class AdminMaterialCrudScreen extends StatefulWidget {
  const AdminMaterialCrudScreen({super.key});
  @override
  State<AdminMaterialCrudScreen> createState() => _AdminMaterialCrudScreenState();
}

class _AdminMaterialCrudScreenState extends State<AdminMaterialCrudScreen> {
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('CRUD Materi & Quiz')),
      floatingActionButton: FloatingActionButton(onPressed: () => _upsertMaterial(context, state), child: const Icon(Icons.add)),
      body: ListView(
        children: state.modules.map((module) {
          return ExpansionTile(
            title: Text(module.title),
            children: module.materials.map((m) {
              return ListTile(
                title: Text(m.title),
                subtitle: Text('Quiz: ${m.quiz.question}'),
                trailing: Wrap(spacing: 8, children: [
                  IconButton(onPressed: () => _upsertMaterial(context, state, module: module, material: m), icon: const Icon(Icons.edit_outlined)),
                  IconButton(onPressed: () => setState(() => state.deleteMaterial(module.id, m.id)), icon: const Icon(Icons.delete_outline)),
                ]),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _upsertMaterial(BuildContext context, AppState state, {ModuleData? module, MaterialData? material}) async {
    final title = TextEditingController(text: material?.title ?? '');
    final content = TextEditingController(text: material?.content ?? '');
    final question = TextEditingController(text: material?.quiz.question ?? '');
    String selectedModule = module?.id ?? state.modules.first.id;
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(material == null ? 'Tambah Materi' : 'Edit Materi'),
        content: StatefulBuilder(
          builder: (context, setDialog) => SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: selectedModule,
                items: state.modules.map((m) => DropdownMenuItem(value: m.id, child: Text(m.title))).toList(),
                onChanged: (v) => setDialog(() => selectedModule = v!),
                decoration: const InputDecoration(labelText: 'Modul'),
              ),
              TextField(controller: title, decoration: const InputDecoration(labelText: 'Judul Materi')),
              TextField(controller: content, decoration: const InputDecoration(labelText: 'Isi Materi')),
              TextField(controller: question, decoration: const InputDecoration(labelText: 'Pertanyaan Quiz')),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final newItem = MaterialData(
                id: material?.id ?? Random().nextInt(999999).toString(),
                title: title.text.trim(),
                content: content.text.trim(),
                quiz: QuizData(
                  id: material?.quiz.id ?? Random().nextInt(999999).toString(),
                  question: question.text.trim(),
                  options: material?.quiz.options ?? const ['A', 'B', 'C', 'D'],
                  correctIndex: material?.quiz.correctIndex ?? 0,
                ),
              );
              if (material == null) {
                state.addMaterial(selectedModule, newItem);
              } else {
                state.updateMaterial(selectedModule, newItem);
              }
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Simpan'),
          )
        ],
      ),
    );
  }
}

class AdminRewardCrudScreen extends StatefulWidget {
  const AdminRewardCrudScreen({super.key});
  @override
  State<AdminRewardCrudScreen> createState() => _AdminRewardCrudScreenState();
}

class _AdminRewardCrudScreenState extends State<AdminRewardCrudScreen> {
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('CRUD Rewarding')),
      floatingActionButton: FloatingActionButton(onPressed: () => _upsertReward(context, state), child: const Icon(Icons.add)),
      body: ListView(
        children: state.rewards.map((r) {
          return ListTile(
            title: Text(r.name),
            subtitle: Text('${r.points} poin | stok ${r.stock}'),
            trailing: Wrap(spacing: 8, children: [
              IconButton(onPressed: () => _upsertReward(context, state, reward: r), icon: const Icon(Icons.edit_outlined)),
              IconButton(onPressed: () => setState(() => state.deleteReward(r.id)), icon: const Icon(Icons.delete_outline)),
            ]),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _upsertReward(BuildContext context, AppState state, {RewardData? reward}) async {
    final name = TextEditingController(text: reward?.name ?? '');
    final points = TextEditingController(text: reward?.points.toString() ?? '');
    final stock = TextEditingController(text: reward?.stock.toString() ?? '');
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(reward == null ? 'Tambah Reward' : 'Edit Reward'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama hadiah')),
          TextField(controller: points, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Poin')),
          TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final item = RewardData(
                id: reward?.id ?? Random().nextInt(999999).toString(),
                name: name.text.trim(),
                points: int.tryParse(points.text.trim()) ?? 0,
                stock: int.tryParse(stock.text.trim()) ?? 0,
              );
              if (reward == null) {
                state.addReward(item);
              } else {
                state.updateReward(item);
              }
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class AdminUserManageScreen extends StatelessWidget {
  const AdminUserManageScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Read/Delete User')),
      body: ListView(
        children: state.users.map((u) {
          return ListTile(
            title: Text(u.name),
            subtitle: Text('${u.email} | ${u.points} poin'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_forever_outlined),
              onPressed: () => state.deleteUser(u.email),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Leaderboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...List.generate(state.leaderboard.length, (i) {
            final row = state.leaderboard[i];
            return Card(child: ListTile(leading: CircleAvatar(child: Text('${i + 1}')), title: Text(row.name), trailing: Text('${row.score}')));
          }),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    final name = TextEditingController(text: state.userName);
    final email = TextEditingController(text: state.email);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Edit Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: email, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              state.updateProfile(name.text.trim(), email.text.trim());
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile diperbarui')));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppProvider.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          SwitchListTile(
            value: state.darkMode,
            onChanged: (v) => state.setDarkMode(v),
            title: const Text('Dark mode'),
          ),
          SwitchListTile(
            value: state.musicEnabled,
            onChanged: (v) => state.toggleMusic(v),
            title: const Text('Music default off'),
            subtitle: const Text('Shape of My Heart - Backstreet Boys'),
          ),
          const ListTile(
            title: Text('Notifikasi'),
            subtitle: Text('Pengingat belajar harian'),
          ),
          const ListTile(
            title: Text('Privasi dan keamanan'),
            subtitle: Text('Sesi login, data, dan kebijakan'),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () async {
              await state.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class ModuleData {
  ModuleData({required this.id, required this.title, required this.description, required this.materials});
  final String id;
  final String title;
  final String description;
  final List<MaterialData> materials;
}

class MaterialData {
  MaterialData({required this.id, required this.title, required this.content, required this.quiz});
  final String id;
  final String title;
  final String content;
  final QuizData quiz;
}

class QuizData {
  QuizData({required this.id, required this.question, required this.options, required this.correctIndex});
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
}

class RewardData {
  RewardData({required this.id, required this.name, required this.points, required this.stock});
  final String id;
  final String name;
  final int points;
  final int stock;
}

class LeaderboardData {
  LeaderboardData({required this.name, required this.score});
  final String name;
  final int score;
}

class UserData {
  UserData({required this.name, required this.email, required this.points});
  final String name;
  final String email;
  final int points;
}
