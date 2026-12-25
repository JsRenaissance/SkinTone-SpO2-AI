import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config.dart';
import '../skin_tier.dart';

class HomeTab extends StatefulWidget {
  final VoidCallback onNavigateToMeasure;

  const HomeTab({super.key, required this.onNavigateToMeasure});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final storage = const FlutterSecureStorage();
  late Future<Map<String, dynamic>?> _latestRecordFuture;
  String _currentProfileName = "나";

  @override
  void initState() {
    super.initState();
    _loadProfileName();
    _latestRecordFuture = _fetchLatestRecord(); // 초기 데이터 로딩
  }

  Future<void> _loadProfileName() async {
    String? name = await storage.read(key: 'selected_profile');
    if (name != null && mounted) {
      setState(() {
        _currentProfileName = name;
      });
    }
  }

  // 최근 측정 기록 조회
  Future<Map<String, dynamic>?> _fetchLatestRecord() async {
    String? token = await storage.read(key: 'jwt_token');
    String? profileName = await storage.read(key: 'selected_profile');

    if (token == null || profileName == null) {
      return null; // 로그인이 안 된 상태라면 에러 대신 null 반환
    }

    final url = Uri.parse('$apiBaseUrl/health/history?profileName=${Uri.encodeQueryComponent(profileName)}');

    String authHeader = token.startsWith('Bearer ') ? token : 'Bearer $token';

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authHeader,
        },
      ).timeout(const Duration(seconds: 5)); // 5초 타임아웃 추가

      if (response.statusCode == 200) {
        // 한글 깨짐 방지
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body.isEmpty) return null;

        // 백엔드가 오름차순으로 준다고 가정하고 마지막 항목을 사용
        return body.last as Map<String, dynamic>;
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("HomeTab Fetch Error: $e");
      return null; // 네트워크 오류 시에는 빈 화면 표시
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$_currentProfileName님의',
            style: const TextStyle(fontSize: 22, color: Colors.blueGrey),
          ),
          const Text(
            '최근 건강 상태입니다.',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -1),
          ),
          const SizedBox(height: 30),

          // FutureBuilder 영역
          Expanded( 
            child: SingleChildScrollView( // 작은 화면 대비 스크롤
              child: FutureBuilder<Map<String, dynamic>?>(
                future: _latestRecordFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoadingCard();
                  }

                  if (!snapshot.hasData || snapshot.data == null) {
                    return _buildEmptyCard();
                  }

                  final data = snapshot.data!;
                  return _buildDataCard(data);
                },
              ),
            ),
          ),

          // 측정 시작 버튼
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 3,
            ),
            icon: const Icon(Icons.play_circle_filled, size: 28),
            label: const Text('새로운 측정 시작', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            onPressed: widget.onNavigateToMeasure,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // --- UI 컴포넌트 분리 (코드 가독성) ---

  Widget _buildLoadingCard() => Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
  );

  Widget _buildEmptyCard() => Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        children: [
          Icon(Icons.monitor_heart_outlined, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('아직 측정 기록이 없어요', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Text('지금 바로 건강 상태를 체크해보세요!', style: TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
    ),
  );

  Widget _buildDataCard(Map<String, dynamic> data) {
    DateTime date = DateTime.parse(data['measuredAt']);
    String formattedDate = "${date.month}월 ${date.day}일 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";

    return Card(
      elevation: 5,
      shadowColor: Colors.blueAccent.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('최근 측정 데이터', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoColumn('산소포화도', '${data['spo2']}', '%', Colors.blue),
                Container(width: 1, height: 50, color: Colors.grey[200]), // 구분선
                _buildInfoColumn('평균 심박수', '${data['bpm']}', 'bpm', Colors.redAccent),
              ],
            ),
            if (data['skinTier'] != null) ...[
              const SizedBox(height: 20),
              Text('피부톤 단계 ${skinTierLabel(data['skinTier'] as int)}',
                  style: const TextStyle(color: Colors.brown)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String title, String value, String unit, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.black54)),
        const SizedBox(height: 5),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(width: 2),
            Text(unit, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}
