import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'theme.dart';

class FirebaseInitGate extends StatelessWidget {
  const FirebaseInitGate({super.key, this.forcedRole});
  final AppRole? forcedRole;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark: false),
      darkTheme: buildTheme(dark: true),
      home: FutureBuilder<FirebaseApp>(
        future: Firebase.initializeApp(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const _FirebaseLoadingScreen();
          }
          if (snap.hasError) {
            return _FirebaseSetupScreen(error: snap.error);
          }
          return DualAppRoot(forcedRole: forcedRole);
        },
      ),
    );
  }
}

class _FirebaseLoadingScreen extends StatelessWidget {
  const _FirebaseLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _FirebaseSetupScreen extends StatelessWidget {
  const _FirebaseSetupScreen({this.error});
  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              const Text(
                'Firebase belum tersetup',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Aplikasi butuh konfigurasi Firebase Android agar Firestore/Auth tidak error (core/no-app).',
              ),
              const SizedBox(height: 16),
              const Text('Yang harus Anda lakukan:', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('1) Firebase Console → Project settings → Add app (Android)'),
              const Text('2) Package name: lihat `android/app/src/main/AndroidManifest.xml` (applicationId).'),
              const Text('3) Download `google-services.json`'),
              const Text('4) Taruh di: `android/app/google-services.json`'),
              const SizedBox(height: 8),
              const Text('5) Pastikan Gradle plugin Google Services aktif (akan saya rapikan kalau perlu).'),
              const SizedBox(height: 16),
              Text(
                'Error saat init:\n$error',
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

