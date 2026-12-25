import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http; // 회원탈퇴 API 호출을 위해 추가
import 'login_screen.dart';
import 'profile_screen.dart';
import 'device_register_screen.dart';
import '../config.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final storage = const FlutterSecureStorage();
  String _currentProfileName = "불러오는 중...";

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  // 현재 사용 중인 프로필 이름 불러오기
  Future<void> _loadCurrentProfile() async {
    String? name = await storage.read(key: 'selected_profile');
    if (name != null && mounted) {
      setState(() {
        _currentProfileName = name;
      });
    }
  }

  // ==== [로직 1] 프로필 전환 ====
  Future<void> _switchProfile() async {
    await storage.delete(key: 'selected_profile');
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const profile_screen()),
            (route) => false,
      );
    }
  }

  // ==== [로직 2] 로그아웃 ====
  Future<void> _logout() async {
    await storage.deleteAll();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const login_screen()),
            (route) => false,
      );
    }
  }

  // ==== [로직 3] 회원 탈퇴 (서버 API 연동) ====
  Future<void> _withdraw() async {
    String? token = await storage.read(key: 'jwt_token');
    if (token == null) return;

    final url = Uri.parse('$apiBaseUrl/user/withdraw');
    String authHeader = token.startsWith('Bearer ') ? token : 'Bearer $token';

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authHeader,
        },
      );

      if (response.statusCode == 200) {
        // 1. 서버 삭제 성공 시 로컬 금고 비우기
        await storage.deleteAll();

        if (mounted) {
          _showSnackBar("탈퇴가 완료되었습니다. 이용해주셔서 감사합니다.", Colors.blueGrey);
          // 2. 로그인 화면으로 강제 이동
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const login_screen()),
                (route) => false,
          );
        }
      } else {
        _showSnackBar("탈퇴 처리 중 오류가 발생했습니다. (Error: ${response.statusCode})", Colors.redAccent);
      }
    } catch (e) {
      _showSnackBar("네트워크 에러가 발생했습니다.", Colors.redAccent);
    }
  }

  // 알림 스낵바
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('설정', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ==== 1. 현재 프로필 표시 카드 ====
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.blueAccent,
                    child: Icon(Icons.person, color: Colors.white, size: 35),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('현재 로그인 프로필', style: TextStyle(fontSize: 14, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(
                        _currentProfileName,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),

          // ==== 2. 기기 관리 섹션 ====
          const Padding(
            padding: EdgeInsets.only(left: 10, bottom: 10),
            child: Text('기기 관리', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          _buildListTile(Icons.bluetooth_connected, '블루투스 기기 연결/변경', () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const device_register_screen()),
            );
          }),
          const Divider(height: 30),

          // ==== 3. 계정 및 앱 관리 섹션 ====
          const Padding(
            padding: EdgeInsets.only(left: 10, bottom: 10),
            child: Text('계정 및 앱 관리', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          _buildListTile(Icons.people_alt_outlined, '다른 프로필로 전환', _switchProfile),
          _buildListTile(Icons.info_outline, '앱 버전', () {}, trailingText: 'v1.0.0'),
          _buildListTile(
              Icons.logout,
              '로그아웃',
                  () => _showConfirmationDialog('로그아웃', '정말 로그아웃 하시겠습니까?', _logout)
          ),
          _buildListTile(
              Icons.person_remove_alt_1,
              '회원 탈퇴',
                  () => _showConfirmationDialog(
                  '회원 탈퇴',
                  '정말 탈퇴하시겠습니까?\n모든 측정 데이터가 즉시 삭제되며 복구할 수 없습니다.',
                  _withdraw // 탈퇴 로직 연결
              ),
              iconColor: Colors.redAccent,
              textColor: Colors.redAccent
          ),
        ],
      ),
    );
  }

  // 공통 리스트 아이템 위젯
  Widget _buildListTile(IconData icon, String title, VoidCallback onTap, {Color iconColor = Colors.black54, Color textColor = Colors.black87, String? trailingText}) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: TextStyle(color: textColor, fontSize: 16)),
      trailing: trailingText != null
          ? Text(trailingText, style: const TextStyle(color: Colors.grey, fontSize: 14))
          : const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }

  // 확인 팝업
  void _showConfirmationDialog(String title, String content, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(content),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: Text(title, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
