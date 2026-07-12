import 'package:flutter/material.dart';

import 'capture_screen.dart';
import 'history_screen.dart';
import 'pain_input_screen.dart';
import 'paps_input_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ReSquat AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.accessibility_new, size: 96, color: Colors.teal),
            const SizedBox(height: 8),
            const Text(
              'AI 스쿼트 자세 분석 및 재활 운동 추천',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 40),
            _MenuButton(
              icon: Icons.videocam,
              label: '스쿼트 촬영',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CaptureScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _MenuButton(
              icon: Icons.healing,
              label: '통증 부위 입력',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PainInputScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _MenuButton(
              icon: Icons.checklist,
              label: 'PAPS 체력 입력',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PapsInputScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _MenuButton(
              icon: Icons.show_chart,
              label: '기록 보기',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
