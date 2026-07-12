import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../models/squat_session.dart';
import '../services/squat_scoring_engine.dart';
import '../services/storage_service.dart';
import '../widgets/score_gauge.dart';
import 'recommendation_screen.dart';

class AnalysisResultScreen extends StatefulWidget {
  final SquatAnalysisResult analysis;

  const AnalysisResultScreen({super.key, required this.analysis});

  @override
  State<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends State<AnalysisResultScreen> {
  @override
  void initState() {
    super.initState();
    _saveSession();
  }

  Future<void> _saveSession() async {
    final a = widget.analysis;
    await StorageService.instance.addSession(
      SquatSession(
        dateTime: DateTime.now(),
        overallScore: a.overallScore,
        kneeAlignmentScore: a.kneeAlignmentScore,
        backPostureScore: a.backPostureScore,
        balanceScore: a.balanceScore,
        depthScore: a.depthScore,
        riskLevelIndex: a.riskLevel.index,
        riskExplanation: a.riskExplanation,
      ),
    );
  }

  Color _riskColor(BuildContext context) {
    switch (widget.analysis.riskLevel.index) {
      case 0:
        return Colors.green;
      case 1:
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.analysis;
    return Scaffold(
      appBar: AppBar(title: const Text('분석 결과')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Text('자세 점수', style: Theme.of(context).textTheme.titleMedium),
                Text(
                  a.overallScore.toStringAsFixed(0),
                  style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.1,
            children: [
              ScoreGauge(label: '무릎 정렬', score: a.kneeAlignmentScore),
              ScoreGauge(label: '허리 자세', score: a.backPostureScore),
              ScoreGauge(label: '균형', score: a.balanceScore),
              ScoreGauge(label: '스쿼트 깊이', score: a.depthScore),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            color: _riskColor(context).withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(a.riskLevel.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(
                        '무릎 통증 위험도: ${a.riskLevel.label}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _riskColor(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(a.riskExplanation),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.fitness_center),
            label: const Text('추천 운동 보기'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => RecommendationScreen(analysis: a)),
            ),
          ),
        ],
      ),
    );
  }
}
