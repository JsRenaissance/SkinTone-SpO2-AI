import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'device_register_screen.dart';
import '../skin_tier.dart';
import '../config.dart';

enum MeasureState { off, checking, disconnected, waiting, measuring, result }

class MeasureTab extends StatefulWidget {
  final VoidCallback onFinishMeasurement;

  const MeasureTab({super.key, required this.onFinishMeasurement});

  @override
  State<MeasureTab> createState() => _MeasureTabState();
}

class _MeasureTabState extends State<MeasureTab> {
  MeasureState _currentState = MeasureState.checking;
  final storage = const FlutterSecureStorage();
  bool _isSaving = false;

  BluetoothDevice? _targetDevice;

  // 기기에 명령을 보낼 쓰기 전용 특성
  BluetoothCharacteristic? _writeChar;

  StreamSubscription<List<int>>? _spo2Sub, _bpmSub, _tierSub;
  StreamSubscription<BluetoothAdapterState>? _adapterStateSub;

  Timer? _timeoutTimer;

  int finalSpo2 = 0;
  int finalBpm = 0;
  int finalSkinTier = 0;

  @override
  void initState() {
    super.initState();
    _monitorBluetoothState();
  }

  @override
  void dispose() {
    _cleanupResources();
    _adapterStateSub?.cancel();
    super.dispose();
  }

  void _hardReset() {
    _cleanupResources();
    if (mounted) {
      setState(() {
        finalSpo2 = 0;
        finalBpm = 0;
        finalSkinTier = 0;
        _isSaving = false;
        _currentState = MeasureState.checking;
      });
    }
  }

  void _cleanupResources() {
    _timeoutTimer?.cancel();
    _spo2Sub?.cancel();
    _bpmSub?.cancel();
    _tierSub?.cancel();
    _spo2Sub = null;
    _bpmSub = null;
    _tierSub = null;
    _writeChar = null; // 명령 전송 특성도 초기화
  }

  void _monitorBluetoothState() {
    _adapterStateSub = FlutterBluePlus.adapterState.listen((state) {
      if (state == BluetoothAdapterState.on) {
        _checkAlreadyConnected();
      } else {
        if (mounted) setState(() => _currentState = MeasureState.off);
      }
    });
  }

  Future<void> _checkAlreadyConnected() async {
    _cleanupResources();
    await Future.delayed(const Duration(milliseconds: 500));

    List<BluetoothDevice> connected = FlutterBluePlus.connectedDevices;
    try {
      _targetDevice = connected.firstWhere(
            (d) => d.platformName.contains("Smart_Oximeter_AI") || d.advName.contains("Smart_Oximeter_AI"),
      );
      _startBleListening(_targetDevice!);
    } catch (e) {
      if (mounted) setState(() => _currentState = MeasureState.disconnected);
    }
  }

  Future<void> _startBleListening(BluetoothDevice device) async {
    if (mounted) setState(() => _currentState = MeasureState.waiting);
    _resetTimeoutTimer();

    try {
      List<BluetoothService> services = await device.discoverServices();
      for (var service in services) {
        if (service.uuid.toString().toLowerCase().contains("1822")) {
          for (var char in service.characteristics) {
            String uuid = char.uuid.toString().toLowerCase();

            // 앱 -> 기기로 명령을 보낼 'FFF1' 특성 찾기
            if (uuid.contains("fff1")) {
              _writeChar = char;
            }

            // 기기 -> 앱으로 데이터를 받을 특성들 (Notify 설정)
            if (uuid.contains("2a5f") || uuid.contains("2a37") || uuid.contains("2a19")) {
              await char.setNotifyValue(true);

              // 캐시된 이전 값을 받지 않도록 onValueReceived 사용
              var sub = char.onValueReceived.listen((value) {
                if (value.isNotEmpty && mounted) {
                  _resetTimeoutTimer();

                  setState(() {
                    if (uuid.contains("2a5f")) finalSpo2 = value[0];
                    else if (uuid.contains("2a37")) finalBpm = value[0];
                    else if (uuid.contains("2a19")) finalSkinTier = value[0];

                    // 3가지 데이터가 모두 들어오면 결과 화면으로 이동
                    if (finalSpo2 > 0 && finalBpm > 0 && finalSkinTier > 0) {
                      _cleanupResources();
                      _currentState = MeasureState.result;
                    }
                  });
                }
              });

              if (uuid.contains("2a5f")) _spo2Sub = sub;
              else if (uuid.contains("2a37")) _bpmSub = sub;
              else if (uuid.contains("2a19")) _tierSub = sub;
            }
          }
        }
      }
    } catch (e) {
      if (mounted) setState(() => _currentState = MeasureState.disconnected);
    }
  }

  // 기기로 측정 시작 명령(1)을 보내는 함수
  Future<void> _sendStartCommand() async {
    if (_writeChar != null) {
      try {
        await _writeChar!.write([1]); // 아두이노로 숫자 1 전송

        // 전송 성공 시 화면을 '측정 중'으로 즉시 전환
        if (mounted) {
          setState(() => _currentState = MeasureState.measuring);
        }
      } catch (e) {
        _showSnackBar("명령 전송에 실패했습니다. 기기와 가까이 있는지 확인해주세요.", Colors.red);
      }
    } else {
      _showSnackBar("아직 기기 제어 준비가 되지 않았습니다. 잠시 후 다시 시도해주세요.", Colors.orange);
    }
  }

  void _resetTimeoutTimer() {
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(const Duration(minutes: 5), () {
      if (_currentState == MeasureState.waiting || _currentState == MeasureState.measuring) {
        _checkAlreadyConnected();
      }
    });
  }

  // 측정 결과 저장, 90% 미만이면 긴급 팝업
  Future<void> _saveDataToServer() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final url = Uri.parse('$apiBaseUrl/health/record');
    String? token = await storage.read(key: 'jwt_token');
    String? profile = await storage.read(key: 'selected_profile');

    try {
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({
          'spo2': finalSpo2,
          'bpm': finalBpm,
          'skinTier': finalSkinTier,
          'profileName': profile,
        }),
      ).timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final bool alertRequested =
            jsonDecode(utf8.decode(res.bodyBytes))['guardianAlertRequested'] == true;

        // 1. 산소포화도가 90 미만일 때: 긴급 팝업창 띄우기
        if (finalSpo2 < 90) {
          if (!mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false, // 팝업 바깥을 눌러도 안 꺼지게 강제
            builder: (BuildContext context) {
              return AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                title: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
                    SizedBox(width: 8),
                    Text("산소포화도 낮음", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
                content: Text(
                  alertRequested
                      ? "산소포화도가 $finalSpo2%로 측정되어\n보호자에게 이메일 발송을 요청했습니다."
                      : "산소포화도가 $finalSpo2%로 측정되었습니다.\n등록된 보호자가 없어 알림은 보내지 않았습니다.",
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
                actions: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () {
                      Navigator.of(context).pop(); // 팝업 닫기

                      // 팝업 확인을 누른 후 홈 화면으로 이동 및 상태 리셋
                      _hardReset();
                      widget.onFinishMeasurement();
                      _checkAlreadyConnected();
                    },
                    child: const Text("확인", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              );
            },
          );
        } else {
          // 2. 정상 수치일 때: 스낵바만 띄우고 홈으로 이동
          _showSnackBar("측정 결과가 정상적으로 저장되었습니다.", Colors.blue);
          _hardReset();
          widget.onFinishMeasurement();
          _checkAlreadyConnected();
        }
      } else {
        _showSnackBar(
          res.statusCode == 400
              ? "측정값이 정상 범위를 벗어나 저장하지 않았습니다. 다시 측정해 주세요."
              : "저장 실패 (${res.statusCode})",
          Colors.red,
        );
        if (mounted) setState(() => _isSaving = false);
      }
    } catch (e) {
      _showSnackBar("저장 실패", Colors.red);
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnackBar(String m, Color c) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: c, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentState) {
      case MeasureState.off: return _buildOffLayer();
      case MeasureState.checking: return _buildCheckingLayer();
      case MeasureState.disconnected: return _buildConnectLayer();
      case MeasureState.waiting: return _buildWaitLayer();
      case MeasureState.measuring: return _buildMeasureLayer();
      case MeasureState.result: return _buildResultLayer();
    }
  }

  Widget _centeredColumn({required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }

  Widget _buildOffLayer() => _centeredColumn(children: [
    const Icon(Icons.bluetooth_disabled, size: 80, color: Colors.grey),
    const SizedBox(height: 20),
    const Text('블루투스 꺼짐', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 30),
    ElevatedButton(onPressed: () => FlutterBluePlus.turnOn(), child: const Text('블루투스 켜기'))
  ]);

  Widget _buildCheckingLayer() => _centeredColumn(children: [
    const CircularProgressIndicator(),
    const SizedBox(height: 20),
    const Text('상태 확인 중...', style: TextStyle(color: Colors.grey)),
  ]);

  Widget _buildConnectLayer() => _centeredColumn(children: [
    const Icon(Icons.link_off, size: 80, color: Colors.orangeAccent),
    const SizedBox(height: 20),
    const Text('연결된 기기가 없습니다', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 40),
    ElevatedButton(
      onPressed: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (c) => const device_register_screen()));
        _checkAlreadyConnected();
      },
      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, minimumSize: const Size(200, 50)),
      child: const Text('기기 찾기 및 연결', style: TextStyle(color: Colors.white)),
    )
  ]);

  Widget _buildWaitLayer() => _centeredColumn(children: [
    const Icon(Icons.fingerprint, size: 80, color: Colors.green),
    const SizedBox(height: 30),
    const Text('기기 연결 성공!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
    const SizedBox(height: 10),
    const Text('센서에 손가락을 올리고\n아래 버튼을 눌러주세요.', textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
    const SizedBox(height: 40),
    ElevatedButton(
      onPressed: _sendStartCommand,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.redAccent,
        minimumSize: const Size(200, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: const Text('측정 시작하기', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    ),
  ]);

  Widget _buildMeasureLayer() => _centeredColumn(children: [
    const Text('실시간 측정 중', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red)),
    const SizedBox(height: 40),
    const CircularProgressIndicator(color: Colors.red),
    const SizedBox(height: 40),
    const Text('손가락을 떼지 마세요.', style: TextStyle(color: Colors.grey, fontSize: 16)),
  ]);

  Widget _buildResultLayer() => _centeredColumn(children: [
    const Icon(Icons.check_circle, size: 80, color: Colors.blue),
    const SizedBox(height: 15),
    const Text("측정 완료", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 30),
    _resultRow("산소포화도", "$finalSpo2 %", finalSpo2 < 90 ? Colors.red : Colors.blue), // 수치가 낮으면 파란색 대신 빨간색으로 표시
    _resultRow("심박수", "$finalBpm bpm", Colors.redAccent),
    _resultRow("피부톤 단계", skinTierLabel(finalSkinTier), Colors.brown),
    const SizedBox(height: 40),
    ElevatedButton(
      onPressed: _isSaving ? null : _saveDataToServer,
      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, minimumSize: const Size(250, 60)),
      child: _isSaving
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text('서버에 저장하고 홈으로', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    ),
    TextButton(
      onPressed: _isSaving ? null : () { _hardReset(); _checkAlreadyConnected(); },
      child: const Text('저장하지 않고 다시 측정'),
    ),
  ]);

  Widget _resultRow(String label, String val, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 18)),
          Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
