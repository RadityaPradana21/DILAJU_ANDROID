import 'package:flutter/material.dart';

import '../../controller.dart';
import '../../models/user_model.dart';
import '../shells/user_shell.dart';
import '../shells/admin_shell.dart';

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
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 18),
              const Text(
                'DILAJU',
                style: TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: Color(0xFF14AFE8)),
              ),
              const SizedBox(height: 18),
              Text(
                register ? 'BUAT AKUN' : 'LOGIN',
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Color(0xFF14AFE8)),
              ),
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

