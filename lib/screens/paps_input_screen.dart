import 'package:flutter/material.dart';

import '../models/paps_profile.dart';
import '../services/storage_service.dart';
import '../widgets/star_rating.dart';

class PapsInputScreen extends StatefulWidget {
  const PapsInputScreen({super.key});

  @override
  State<PapsInputScreen> createState() => _PapsInputScreenState();
}

class _PapsInputScreenState extends State<PapsInputScreen> {
  int _flexibility = 3;
  int _strength = 3;
  int _endurance = 3;
  BmiCategory _bmi = BmiCategory.normal;

  @override
  void initState() {
    super.initState();
    final existing = StorageService.instance.papsProfile;
    if (existing != null) {
      _flexibility = existing.flexibility;
      _strength = existing.strength;
      _endurance = existing.enduranceStrength;
      _bmi = existing.bmiCategory;
    }
  }

  Future<void> _save() async {
    await StorageService.instance.savePapsProfile(
      PapsProfile(
        flexibility: _flexibility,
        strength: _strength,
        enduranceStrength: _endurance,
        bmiCategoryIndex: _bmi.index,
        updatedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PAPS 체력 정보가 저장되었습니다.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PAPS 체력 입력')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('학교 PAPS 결과를 참고해 자신의 체력 수준을 입력하세요.',
              style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 24),
          StarRating(
            label: '유연성',
            value: _flexibility,
            onChanged: (v) => setState(() => _flexibility = v),
          ),
          const SizedBox(height: 12),
          StarRating(
            label: '근력',
            value: _strength,
            onChanged: (v) => setState(() => _strength = v),
          ),
          const SizedBox(height: 12),
          StarRating(
            label: '근지구력',
            value: _endurance,
            onChanged: (v) => setState(() => _endurance = v),
          ),
          const SizedBox(height: 24),
          const Text('BMI', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: BmiCategory.values.map((c) {
              return ChoiceChip(
                label: Text(c.label),
                selected: _bmi == c,
                onSelected: (_) => setState(() => _bmi = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          ElevatedButton(onPressed: _save, child: const Text('저장')),
        ],
      ),
    );
  }
}
