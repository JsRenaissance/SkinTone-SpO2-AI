import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// PDF 리포트
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../config.dart';

// ==== 데이터 모델 ====
class HealthRecord {
  final int spo2;
  final int bpm;
  final DateTime measuredAt;

  HealthRecord({required this.spo2, required this.bpm, required this.measuredAt});

  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      spo2: json['spo2'] as int,
      bpm: json['bpm'] as int,
      measuredAt: DateTime.parse(json['measuredAt']),
    );
  }
}

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final storage = const FlutterSecureStorage();
  late Future<List<HealthRecord>> _healthDataFuture;
  String _currentProfileName = "나"; // PDF에 찍을 이름 변수 추가

  @override
  void initState() {
    super.initState();
    _loadProfileName();
    _healthDataFuture = _fetchHealthHistory();
  }

  Future<void> _loadProfileName() async {
    String? name = await storage.read(key: 'selected_profile');
    if (name != null && mounted) {
      setState(() {
        _currentProfileName = name;
      });
    }
  }

  // ==== [1] 데이터 조회 (GET) ====
  Future<List<HealthRecord>> _fetchHealthHistory() async {
    String? token = await storage.read(key: 'jwt_token');
    String? profileName = await storage.read(key: 'selected_profile');

    if (token == null || profileName == null) throw Exception("인증 정보가 없습니다.");

    // 최근 기록만 조회
    final url = Uri.parse('$apiBaseUrl/health/recent?profileName=${Uri.encodeQueryComponent(profileName)}');

    String authHeader = token.startsWith('Bearer ') ? token : 'Bearer $token';

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authHeader,
      },
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      // 백엔드가 내림차순(최신순)으로 주므로, 그래프와 리스트를 위해 오름차순(과거->최신)으로 뒤집어서 리턴합니다.
      return body.map((dynamic item) => HealthRecord.fromJson(item)).toList().reversed.toList();
    } else {
      throw Exception("서버 응답 에러: ${response.statusCode}");
    }
  }

  // ==== [2] 오래된 기록 삭제 (DELETE) ====
  Future<void> _deleteOldestRecord() async {
    String? token = await storage.read(key: 'jwt_token');
    String? profileName = await storage.read(key: 'selected_profile');

    if (token == null || profileName == null) return;

    final url = Uri.parse('$apiBaseUrl/health/oldest?profileName=${Uri.encodeQueryComponent(profileName)}');
    String authHeader = token.startsWith('Bearer ') ? token : 'Bearer $token';

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authHeader,
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        if (mounted) {
          _refreshData();
          _showSnackBar("가장 오래된 기록을 삭제했습니다.", Colors.blue);
        }
      } else {
        _showSnackBar("삭제 실패: ${response.statusCode}", Colors.red);
      }
    } catch (e) {
      debugPrint("Delete Error: $e");
      _showSnackBar("네트워크 연결을 확인하세요.", Colors.red);
    }
  }

  void _refreshData() {
    setState(() {
      _healthDataFuture = _fetchHealthHistory();
    });
  }

  void _showSnackBar(String m, Color c) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), backgroundColor: c, behavior: SnackBarBehavior.floating),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("기록 삭제", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("가장 오래된 측정 데이터를 1개 삭제하시겠습니까?"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("취소", style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              _deleteOldestRecord();
            },
            child: const Text("삭제", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ==== [3] PDF 생성 및 공유 로직 ====
  Future<void> _generateAndSharePDF(List<HealthRecord> records) async {
    final pdf = pw.Document();

    // 1. 한글 폰트 로드
    final korFont = await PdfGoogleFonts.nanumGothicRegular();
    final korFontBold = await PdfGoogleFonts.nanumGothicBold();

    // 2. 요약 통계 계산
    double avgSpo2 = records.map((e) => e.spo2).reduce((a, b) => a + b) / records.length;
    int minSpo2 = records.map((e) => e.spo2).reduce((a, b) => a < b ? a : b);
    int avgBpm = (records.map((e) => e.bpm).reduce((a, b) => a + b) / records.length).round();

    // 3. 페이지 그리기 (데이터가 많아도 다음 페이지로 자동 넘어가는 MultiPage 사용)
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: korFont, bold: korFontBold),
        build: (pw.Context context) {
          return [
            // [헤더 영역]
            pw.Header(
              level: 0,
              child: pw.Text("Edge AI Health Analysis Report",
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
            ),
            pw.SizedBox(height: 10),

            // [사용자 정보 영역]
            pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("프로필 (Profile): $_currentProfileName", style: const pw.TextStyle(fontSize: 14)),
                  pw.Text("출력일시: ${DateTime.now().toString().substring(0, 16)}", style: const pw.TextStyle(fontSize: 14)),
                ]
            ),
            pw.Divider(),
            pw.SizedBox(height: 10),

            // [통계 요약 박스]
            pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: const pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.all(pw.Radius.circular(10))
                ),
                child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                    children: [
                      _buildPdfStat("평균 산소포화도", "${avgSpo2.toStringAsFixed(1)} %", PdfColors.blue800, korFontBold),
                      _buildPdfStat("최저 산소포화도", "$minSpo2 %", PdfColors.red700, korFontBold),
                      _buildPdfStat("평균 심박수", "$avgBpm BPM", PdfColors.blue800, korFontBold),
                    ]
                )
            ),
            pw.SizedBox(height: 15),

            // 안내 문구
            pw.Text("※ 본 리포트의 측정 데이터는 스마트폰과 연동된 아두이노 기기에서 실시간 수집되었으며, 기기에서 판별한 피부톤 단계에 따라 보정한 값입니다.",
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
            pw.SizedBox(height: 15),

            // [메인 데이터 표]
            pw.TableHelper.fromTextArray(
              context: context,
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
              headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
              rowDecoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5))
              ),
              cellAlignment: pw.Alignment.center,
              headers: ['측정 일시 (Date)', 'SpO2 (%)', 'BPM', '상태 분석'],
              data: records.reversed.map((r) {
                String fDate = "${r.measuredAt.month}월 ${r.measuredAt.day}일 ${r.measuredAt.hour.toString().padLeft(2, '0')}:${r.measuredAt.minute.toString().padLeft(2, '0')}";
                // 95% 미만이면 경고 표시
                String status = r.spo2 >= 95 ? "정상" : "주의 필요";
                return [fDate, r.spo2.toString(), r.bpm.toString(), status];
              }).toList(),
            ),

            pw.SizedBox(height: 30),

            // [푸터]
            pw.Text("Disclaimer: This application is developed for research and wellness purposes only, and is not intended for medical diagnosis.",
                style: pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Health_Report_$_currentProfileName.pdf',
    );
  }

  // PDF 내부 통계 박스를 그리기 위한 헬퍼 함수
  pw.Widget _buildPdfStat(String title, String value, PdfColor valueColor, pw.Font fontBold) {
    return pw.Column(
        children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
          pw.SizedBox(height: 5),
          pw.Text(value, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: valueColor, font: fontBold)),
        ]
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('건강 분석 리포트', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          // PDF 내보내기 버튼 추가
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.blueAccent),
            tooltip: 'PDF 리포트 생성',
            onPressed: () async {
              try {
                final records = await _healthDataFuture;
                if (records.isNotEmpty) {
                  await _generateAndSharePDF(records);
                } else {
                  _showSnackBar("내보낼 데이터가 없습니다.", Colors.orange);
                }
              } catch (e) {
                _showSnackBar("데이터를 불러오는 중 오류가 발생했습니다.", Colors.red);
              }
            },
          ),
          IconButton(icon: const Icon(Icons.delete_sweep, color: Colors.redAccent), onPressed: _confirmDelete),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
        ],
      ),
      body: FutureBuilder<List<HealthRecord>>(
        future: _healthDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text("데이터 로드 실패\n${snapshot.error}", textAlign: TextAlign.center));
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("측정 기록이 없습니다."));

          final records = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegend(),
                const SizedBox(height: 10),
                _buildChart(records),
                const SizedBox(height: 35),
                const Text("상세 히스토리", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                _buildHistoryList(records),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- UI 구성 함수들 ---

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _legendItem("SpO2", Colors.blue),
        const SizedBox(width: 15),
        _legendItem("BPM", Colors.redAccent),
      ],
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildChart(List<HealthRecord> records) {
    List<FlSpot> spo2Spots = [];
    List<FlSpot> bpmSpots = [];

    for (int i = 0; i < records.length; i++) {
      spo2Spots.add(FlSpot(i.toDouble(), records[i].spo2.toDouble()));
      bpmSpots.add(FlSpot(i.toDouble(), records[i].bpm.toDouble()));
    }

    return Container(
      height: 220,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(20)),
      child: LineChart(
        LineChartData(
          minY: 40, maxY: 110,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(spots: spo2Spots, isCurved: true, color: Colors.blue, barWidth: 4, dotData: const FlDotData(show: true)),
            LineChartBarData(spots: bpmSpots, isCurved: true, color: Colors.redAccent, barWidth: 4, dotData: const FlDotData(show: true)),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList(List<HealthRecord> records) {
    // 화면의 리스트는 최신순(내림차순)으로 보여주기 위해 뒤집습니다.
    final reversed = records.reversed.toList();
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reversed.length,
      itemBuilder: (context, index) {
        final r = reversed[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey[100]!),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${r.measuredAt.month}/${r.measuredAt.day} ${r.measuredAt.hour.toString().padLeft(2, '0')}:${r.measuredAt.minute.toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 4),
                  const Text("측정 완료", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
              Row(
                children: [
                  _recordValue("${r.spo2}", "%", Colors.blue),
                  const SizedBox(width: 25),
                  _recordValue("${r.bpm}", "bpm", Colors.redAccent),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Widget _recordValue(String val, String unit, Color color) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        Text(unit, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
