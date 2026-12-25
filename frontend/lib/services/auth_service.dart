import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config.dart';

class auth_service {
  static const String base_url = '$apiBaseUrl/user';

  final storage = const FlutterSecureStorage();

  // 회원가입 API
  Future<bool> signup(String email, String password, String nickname) async {
    final response = await http.post(
      Uri.parse('$base_url/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'nickname': nickname}),
    );
    return response.statusCode == 200;
  }

  // 로그인 API (성공 시 토큰 저장)
  Future<bool> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$base_url/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await storage.write(key: 'jwt_token', value: data['token']);
      return true;
    }
    return false;
  }
}
