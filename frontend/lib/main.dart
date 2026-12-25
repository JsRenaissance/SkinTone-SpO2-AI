import 'package:flutter/material.dart';

import 'screen/login_screen.dart';
import 'screen/home_tab.dart';
import 'screen/measure_tab.dart';
import 'screen/dashboard_tab.dart';
import 'screen/settings_tab.dart';
import 'screen/guardian_tab.dart'; // 보호자 SOS 탭

void main() {
  runApp(const SpO2App());
}

class SpO2App extends StatelessWidget {
  const SpO2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '스마트 산소포화도 앱',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const login_screen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      // Tab 0: 홈 화면
      HomeTab(onNavigateToMeasure: () => _onItemTapped(1)),

      // Tab 1: 측정 화면
      MeasureTab(onFinishMeasurement: () => _onItemTapped(0)),

      // Tab 2: 대시보드 화면
      const DashboardTab(),

      // Tab 3: 보호자 SOS 화면
      const GuardianTab(),

      // Tab 4: 설정 화면
      const SettingsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
            'SkinTone-SpO2',
            style: TextStyle(fontWeight: FontWeight.bold)
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),

      // IndexedStack: 탭을 이동해도 화면 상태 유지
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // 탭이 5개이므로 fixed 설정
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: '홈'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), activeIcon: Icon(Icons.favorite), label: '측정'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), activeIcon: Icon(Icons.bar_chart), label: '대시보드'),
          BottomNavigationBarItem(icon: Icon(Icons.health_and_safety_outlined), activeIcon: Icon(Icons.health_and_safety), label: '보호자'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: '설정'),
        ],
      ),
    );
  }
}
