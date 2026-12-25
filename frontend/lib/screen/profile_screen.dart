import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../main.dart';

class profile_screen extends StatefulWidget {
  const profile_screen({super.key});

  @override
  State<profile_screen> createState() => _profile_screenState();
}

class _profile_screenState extends State<profile_screen> {
  final storage = const FlutterSecureStorage();
  bool _isLoading = true;

  List<Map<String, dynamic>> _profiles = [];

  final List<IconData> _iconPool = [
    Icons.person, Icons.face_3, Icons.face, Icons.face_2, Icons.face_4, Icons.pets, Icons.child_care
  ];
  final List<Color> _colorPool = [
    Colors.blue, Colors.pink, Colors.green, Colors.orange, Colors.purple, Colors.teal, Colors.indigo, Colors.amber
  ];

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    String? savedData = await storage.read(key: 'profiles_data');

    if (savedData != null) {
      List<dynamic> decodedData = jsonDecode(savedData);
      _profiles = decodedData.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      _profiles = [
        {'name': '내 프로필', 'iconIdx': 0, 'colorIdx': 0},
        {'name': '어머니', 'iconIdx': 1, 'colorIdx': 1},
        {'name': '아버지', 'iconIdx': 2, 'colorIdx': 2},
      ];
      await _saveProfiles();
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveProfiles() async {
    String encodedData = jsonEncode(_profiles);
    await storage.write(key: 'profiles_data', value: encodedData);
  }

  void _showAddDialog() {
    TextEditingController nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('새 프로필 추가', style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              hintText: '이름을 입력하세요 (예: 할머니)',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                if (nameController.text.trim().isNotEmpty) {
                  setState(() {
                    _profiles.add({
                      'name': nameController.text.trim(),
                      'iconIdx': Random().nextInt(_iconPool.length),
                      'colorIdx': Random().nextInt(_colorPool.length),
                    });
                  });
                  await _saveProfiles();
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('추가', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('프로필 삭제', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text('${_profiles[index]['name']} 님의 프로필을 정말 삭제하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                setState(() {
                  _profiles.removeAt(index);
                });
                await _saveProfiles();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('삭제', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필 선택'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '누구의 건강을 측정할까요?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '💡 프로필 카드를 길게 누르면 삭제할 수 있습니다.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  ...List.generate(_profiles.length, (index) {
                    final profile = _profiles[index];

                    int iconIndex = profile['iconIdx'] ?? 0;
                    int colorIndex = profile['colorIdx'] ?? 0;

                    if (iconIndex >= _iconPool.length) iconIndex = 0;
                    if (colorIndex >= _colorPool.length) colorIndex = 0;

                    return _build_profile_card(
                      context,
                      profile['name'],
                      _iconPool[iconIndex],
                      _colorPool[colorIndex],
                      index,
                    );
                  }),

                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: InkWell(
                      onTap: _showAddDialog,
                      borderRadius: BorderRadius.circular(16),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_circle_outline, size: 50, color: Colors.grey),
                          SizedBox(height: 10),
                          Text('새 프로필 추가', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build_profile_card(BuildContext context, String name, IconData icon, Color color, int index) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          // 프로필 이름 저장
          await storage.write(key: 'selected_profile', value: name);

          if (context.mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const MainScreen()),
            );
          }
        },
        onLongPress: () {
          _showDeleteDialog(index);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
                radius: 40,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, size: 40, color: color)
            ),
            const SizedBox(height: 12),
            Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
