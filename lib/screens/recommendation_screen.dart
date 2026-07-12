import 'package:flutter/material.dart';

import '../models/pain_record.dart';
import '../services/gpt_recommendation_service.dart';
import '../services/settings_service.dart';
import '../services/squat_scoring_engine.dart';
import '../services/storage_service.dart';
import '../widgets/exercise_card.dart';

class RecommendationScreen extends StatefulWidget {
  final SquatAnalysisResult analysis;

  const RecommendationScreen({super.key, required this.analysis});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  RecommendationResult? _result;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final apiKey = await SettingsService.instance.getOpenAiApiKey();
    final paps = StorageService.instance.papsProfile;
    final painByArea = <String, int>{
      for (final r in StorageService.instance.latestPainRecords) r.area.label: r.severity,
    };

    final result = await GptRecommendationService.recommend(
      apiKey: apiKey,
      analysis: widget.analysis,
      paps: paps,
      painByArea: painByArea,
    );

    if (!mounted) return;
    setState(() {
      _result = result;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('오늘의 추천 운동')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  color: Colors.teal.withOpacity(0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          _result!.fromGpt ? Icons.auto_awesome : Icons.rule,
                          color: Colors.teal,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_result!.summary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_result!.exercises.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('현재 특별히 보완이 필요한 항목이 없습니다. 좋은 자세를 유지하세요!'),
                  )
                else
                  ..._result!.exercises.map((e) => ExerciseCard(exercise: e)),
              ],
            ),
    );
  }
}
