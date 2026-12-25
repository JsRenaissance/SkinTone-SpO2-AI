import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../main.dart';

class device_register_screen extends StatefulWidget {
  const device_register_screen({super.key});

  @override
  State<device_register_screen> createState() => _device_register_screen_state();
}

class _device_register_screen_state extends State<device_register_screen> {
  bool _isScanning = false;
  bool _isConnecting = false; // 연결 중 상태 추가
  List<ScanResult> _scanResults = [];
  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<bool>? _isScanningSub;

  @override
  void initState() {
    super.initState();
    _scanSub = FlutterBluePlus.onScanResults.listen((results) {
      if (mounted) {
        setState(() {
          _scanResults = results.where((r) => r.device.platformName.isNotEmpty).toList();
        });
      }
    });

    _isScanningSub = FlutterBluePlus.isScanning.listen((state) {
      if (mounted) setState(() => _isScanning = state);
    });

    _startScan();
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _isScanningSub?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  void _startScan() async {
    if (await FlutterBluePlus.adapterState.first != BluetoothAdapterState.on) {
      _showSnackBar("블루투스를 먼저 켜주세요.", Colors.orange);
      return;
    }

    setState(() => _scanResults.clear());
    // 15초 동안 주변 기기를 찾습니다.
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
  }

  // 기기 연결
  Future<void> _connectToDevice(BluetoothDevice device) async {
    if (_isConnecting) return; // 이미 연결 시도 중이면 중복 실행 방지

    setState(() => _isConnecting = true);

    try {
      // 1. 연결 시도 전 스캔을 중지하여 연결 성공률을 높입니다.
      await FlutterBluePlus.stopScan();

      // 2. 연결 시도 (타임아웃 10초)
      await device.connect(timeout: const Duration(seconds: 10), autoConnect: false);

      if (mounted) {
        _showSnackBar("${device.platformName} 연결 성공!", Colors.green);
        // 3. 연결 성공 시 메인 화면으로 이동
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
              (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isConnecting = false);
        _showSnackBar("연결 실패: 기기 전원을 확인하세요.", Colors.red);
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
        title: const Text('기기 찾기', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isScanning ? Icons.stop : Icons.refresh),
            onPressed: _isScanning || _isConnecting ? () => FlutterBluePlus.stopScan() : _startScan,
          )
        ],
      ),
      body: Column(
        children: [
          // 스캔 중이거나 연결 중일 때 상단 바 표시
          if (_isScanning || _isConnecting)
            const LinearProgressIndicator(backgroundColor: Colors.blue),

          Expanded(
            child: _scanResults.isEmpty
                ? _buildEmptyUI()
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _scanResults.length,
              itemBuilder: (context, index) {
                final result = _scanResults[index];
                final device = result.device;
                final bool isTarget = device.platformName.contains("Smart_Oximeter_AI");

                return Card(
                  elevation: isTarget ? 4 : 1,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: isTarget ? const BorderSide(color: Colors.blueAccent, width: 2) : BorderSide.none,
                  ),
                  child: ListTile(
                    leading: Icon(Icons.bluetooth, color: isTarget ? Colors.blueAccent : Colors.grey),
                    title: Text(
                      device.platformName,
                      style: TextStyle(fontWeight: isTarget ? FontWeight.bold : FontWeight.normal),
                    ),
                    subtitle: Text(device.remoteId.str),
                    trailing: _isConnecting && isTarget
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : ElevatedButton(
                      onPressed: _isConnecting ? null : () => _connectToDevice(device),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isTarget ? Colors.blueAccent : Colors.grey[700],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('연결', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyUI() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.search_off, size: 70, color: Colors.grey[300]),
        const SizedBox(height: 20),
        const Text(
          "주변에 측정 기기가 없습니다.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        const Text(
          "기기의 전원이 켜져 있는지 확인해 주세요.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black26, fontSize: 14),
        ),
        const SizedBox(height: 30),
        ElevatedButton.icon(
          onPressed: _isScanning ? null : _startScan,
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text("다시 스캔하기"),
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.blueAccent,
            backgroundColor: Colors.white,
            side: const BorderSide(color: Colors.blueAccent),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      ],
    ),
  );
}
