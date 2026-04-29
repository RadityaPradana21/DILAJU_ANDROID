import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/firebase_init_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FirebaseInitGate(forcedRole: AppRole.admin));
}
