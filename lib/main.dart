import 'package:flutter/material.dart';

import 'app/firebase_init_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureIflnitialized();
  runApp(const FirebaseInitGate());
}

