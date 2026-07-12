import 'package:flutter/material.dart';

import '../models/pain_record.dart';
import '../services/storage_service.dart';
import '../widgets/body_diagram.dart';

class PainInputScreen extends StatefulWidget {
  const PainInputScreen({super.key});

  @override
  State<PainInputScreen> createState() => _PainInputScreenState();
}

class _PainInputScreenState extends State<PainInputScreen> {
  final Map<PainArea, int> _severities = {};

  Future<void> _onAreaTap(PainArea area) async {
    var sliderValue = (_severities[area] ?? 5).toDouble();
    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('${area.label} 통증 강도'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${sliderValue.round()} / 10', style: const TextStyle(fontSize: 24)),
                  Slider(
                    value: sliderValue,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: sliderValue.round().toString(),
                    onChanged: (v) => setDialogState(() => sliderValue = v),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('취소'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(sliderValue.round()),
                  child: const Text('확인'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() => _severities[area] = result);
    }
  }

  Future<void> _save() async {
    if (_severities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('통증 부위를 하나 이상 선택해 주세요.')),
      );
      return;
    }
    final now = DateTime.now();
    for (final entry in _severities.entries) {
      await StorageService.instance.addPainRecord(
        PainRecord(dateTime: now, areaIndex: entry.key.index, severity: entry.value),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('통증 정보가 저장되었습니다.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('통증 부위 입력')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('그림을 눌러 통증 위치를 선택하고 강도를 입력하세요.',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            Expanded(
              child: BodyDiagram(severities: _severities, onAreaTap: _onAreaTap),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _save, child: const Text('저장')),
          ],
        ),
      ),
    );
  }
}
