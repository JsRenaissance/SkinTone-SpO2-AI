import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config.dart';

class GuardianTab extends StatefulWidget {
  const GuardianTab({super.key});

  @override
  State<GuardianTab> createState() => _GuardianTabState();
}

class _GuardianTabState extends State<GuardianTab> {
  final storage = const FlutterSecureStorage();
  final _emailController = TextEditingController();

  String _currentProfileName = "나";
  bool _isSosActive = false;
  bool _isLoading = false; // 로딩 상태 관리 변수

  @override
  void initState() {
    super.initState();
    _initialLoad(); // 화면이 처음 열릴 때 프로필과 저장된 보호자 정보 모두 불러오기
  }

  // 내 폰(로컬)에 저장된 이 프로필의 보호자 정보와 활성 상태 읽기
  Future<void> _initialLoad() async {
    String? name = await storage.read(key: 'selected_profile');

    if (name != null) {
      String? savedEmail = await storage.read(key: '${name}_guardian_email');
      String? savedStatus = await storage.read(key: '${name}_sos_status');

      if (mounted) {
        setState(() {
          _currentProfileName = name;
          if (savedEmail != null) _emailController.text = savedEmail;
          _isSosActive = savedStatus == 'true'; // 문자열 'true'를 bool로 변환
        });
      }
    }
  }

  Future<void> _saveGuardianInfo() async {
    if (_emailController.text.isEmpty) {
      _showSnackBar("보호자 이메일을 입력해주세요.", Colors.orange);
      return;
    }

    String? token = await storage.read(key: 'jwt_token');
    if (token == null) return;

    // 버튼을 누르면 로딩 상태를 true로 변경하여 UI 업데이트
    setState(() {
      _isLoading = true;
    });

    final url = Uri.parse('$apiBaseUrl/profile/guardian');
    String authHeader = token.startsWith('Bearer ') ? token : 'Bearer $token';

    try {
      // 로딩 화면을 살짝 더 보여주기 위한 0.5초 인위적 딜레이 (UX용)
      await Future.delayed(const Duration(milliseconds: 500));

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authHeader,
        },
        body: jsonEncode({
          'profileName': _currentProfileName,
          'guardianEmail': _emailController.text,
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        // 서버 저장 성공 시, 내 폰(로컬)에도 저장하여 다음 번에 기억하게 함
        await storage.write(key: '${_currentProfileName}_guardian_email', value: _emailController.text);
        await storage.write(key: '${_currentProfileName}_sos_status', value: 'true');

        setState(() {
          _isSosActive = true;
        });
        _showSnackBar("[$_currentProfileName] 프로필의 보호자 알림이 활성화되었습니다!", Colors.blue);
      } else {
        _showSnackBar("저장 실패: ${response.statusCode}", Colors.red);
      }
    } catch (e) {
      _showSnackBar("서버 연결에 실패했습니다.", Colors.red);
    } finally {
      // 성공하든 실패하든 통신이 끝나면 로딩 상태를 false로 복구
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(String m, Color c) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), backgroundColor: c, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('보호자 안심 설정', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue[100]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("현재 설정 대상", style: TextStyle(color: Colors.blueGrey, fontSize: 13)),
                  const SizedBox(height: 5),
                  Text("$_currentProfileName 프로필", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 로딩 상태에 따라 안내 문구와 아이콘 동적 변경
            Row(
              children: [
                Icon(
                    _isLoading ? Icons.hourglass_empty // 로딩 중일 땐 모래시계
                        : _isSosActive ? Icons.security : Icons.info_outline,
                    color: _isLoading ? Colors.orange
                        : _isSosActive ? Colors.green : Colors.grey
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _isLoading ? "기능을 활성화하는 중입니다..." // 로딩 문구
                        : _isSosActive ? "SOS 모니터링이 작동 중입니다." : "보호자 정보를 입력하면 활성화됩니다.",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _isLoading ? Colors.orange
                            : _isSosActive ? Colors.green : Colors.grey[600]
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              enabled: !_isLoading, // 로딩 중엔 입력 금지
              decoration: InputDecoration(
                labelText: "보호자 이메일",
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 30),

            // 버튼 로딩 애니메이션 (CircularProgressIndicator) 적용
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                // 로딩 중이거나 이미 켜져있으면 버튼 비활성화 (null)
                onPressed: _isLoading ? null : _saveGuardianInfo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isSosActive ? Colors.green : Colors.blueAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isLoading
                    ? const SizedBox(
                    height: 24, width: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2) // 뱅글뱅글 로딩
                )
                    : Text(
                  _isSosActive ? "정보 업데이트" : "확인 및 SOS 기능 활성화",
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
