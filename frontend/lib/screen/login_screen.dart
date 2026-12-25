import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'profile_screen.dart';
import 'signup_screen.dart';

class login_screen extends StatefulWidget {
  const login_screen({super.key});

  @override
  State<login_screen> createState() => _login_screen_state();
}

class _login_screen_state extends State<login_screen> {
  final TextEditingController _email_controller = TextEditingController();
  final TextEditingController _pw_controller = TextEditingController();
  final auth_service _auth = auth_service();

  void _handle_login() async {
    bool success = await _auth.login(_email_controller.text.trim(), _pw_controller.text.trim());
    if (success) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const profile_screen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.favorite, size: 80, color: Colors.redAccent),
            const Text('SkinTone-SpO2', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            TextField(controller: _email_controller, decoration: const InputDecoration(labelText: '이메일', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: _pw_controller, obscureText: true, decoration: const InputDecoration(labelText: '비밀번호', border: OutlineInputBorder())),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _handle_login, child: const Text('로그인')),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const signup_screen())),
              child: const Text('계정이 없으신가요? 회원가입'),
            ),
          ],
        ),
      ),
    );
  }
}
