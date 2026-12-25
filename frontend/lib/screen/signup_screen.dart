import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class signup_screen extends StatefulWidget {
  const signup_screen({super.key});

  @override
  State<signup_screen> createState() => _signup_screen_state();
}

class _signup_screen_state extends State<signup_screen> {
  final TextEditingController _email_controller = TextEditingController();
  final TextEditingController _pw_controller = TextEditingController();
  final TextEditingController _nick_controller = TextEditingController();
  final auth_service _auth = auth_service();

  void _handle_signup() async {
    bool success = await _auth.signup(
      _email_controller.text.trim(),
      _pw_controller.text.trim(),
      _nick_controller.text.trim(),
    );
    if (success) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const login_screen()));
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
            const Text('회원가입', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            TextField(controller: _email_controller, decoration: const InputDecoration(labelText: '이메일', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: _pw_controller, obscureText: true, decoration: const InputDecoration(labelText: '비밀번호', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: _nick_controller, decoration: const InputDecoration(labelText: '닉네임', border: OutlineInputBorder())),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _handle_signup, child: const Text('가입하기')),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('이미 계정이 있나요? 로그인')),
          ],
        ),
      ),
    );
  }
}
