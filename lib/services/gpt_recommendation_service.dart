import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants.dart';
import '../data/exercise_library.dart';
import '../models/paps_profile.dart';
import 'squat_scoring_engine.dart';

class RecommendationResult {
  final String summary;
  final List<ExerciseStep> exercises;
  final bool fromGpt;

  RecommendationResult({
    required this.summary,
    required this.exercises,
    required this.fromGpt,
  });
}

class GptRecommendationService {
  static const _endpoint = 'https://api.openai.com/v1/chat/completions';

  /// GPT API를 호출해 자세/PAPS/통증 정보를 종합한 맞춤 설명을 생성한다.
  /// API 키가 없거나 호출이 실패하면 규칙 기반 매핑(exercise_library)으로 폴백한다.
  static Future<RecommendationResult> recommend({
    required String? apiKey,
    required SquatAnalysisResult analysis,
    required PapsProfile? paps,
    required Map<String, int> painByArea, // area label -> severity(1-10)
  }) async {
    final fallbackExercises =
        ExerciseLibrary.exercisesFor(analysis.detectedProblems);

    if (apiKey == null || apiKey.trim().isEmpty) {
      return RecommendationResult(
        summary: _fallbackSummary(analysis, painByArea),
        exercises: fallbackExercises,
        fromGpt: false,
      );
    }

    try {
      final prompt = _buildPrompt(analysis, paps, painByArea);
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'system',
              'content':
                  '당신은 청소년 스포츠 재활 트레이너입니다. 스쿼트 자세 분석 결과, PAPS 체력 수준, 통증 부위를 '
                      '종합하여 한국어로 2~3문장의 간단한 코멘트만 작성하세요. 운동 목록은 별도로 처리되니 코멘트만 반환하세요.'
            },
            {'role': 'user', 'content': prompt},
          ],
          'temperature': 0.5,
          'max_tokens': 300,
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        return RecommendationResult(
          summary: _fallbackSummary(analysis, painByArea),
          exercises: fallbackExercises,
          fromGpt: false,
        );
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final content =
          body['choices']?[0]?['message']?['content'] as String?;

      return RecommendationResult(
        summary: content?.trim().isNotEmpty == true
            ? content!.trim()
            : _fallbackSummary(analysis, painByArea),
        exercises: fallbackExercises,
        fromGpt: true,
      );
    } catch (_) {
      return RecommendationResult(
        summary: _fallbackSummary(analysis, painByArea),
        exercises: fallbackExercises,
        fromGpt: false,
      );
    }
  }

  static String _buildPrompt(SquatAnalysisResult analysis, PapsProfile? paps,
      Map<String, int> painByArea) {
    final buffer = StringBuffer();
    buffer.writeln('스쿼트 자세 점수: 종합 ${analysis.overallScore.toStringAsFixed(0)}점, '
        '무릎정렬 ${analysis.kneeAlignmentScore.toStringAsFixed(0)}점, '
        '허리자세 ${analysis.backPostureScore.toStringAsFixed(0)}점, '
        '균형 ${analysis.balanceScore.toStringAsFixed(0)}점, '
        '깊이 ${analysis.depthScore.toStringAsFixed(0)}점.');
    buffer.writeln('무릎 통증 위험도: ${analysis.riskLevel.label} (${analysis.riskExplanation})');
    if (paps != null) {
      buffer.writeln('PAPS 체력: 유연성 ${paps.flexibility}/5, 근력 ${paps.strength}/5, '
          '근지구력 ${paps.enduranceStrength}/5, BMI ${paps.bmiCategory.label}.');
    }
    if (painByArea.isNotEmpty) {
      final painDesc =
          painByArea.entries.map((e) => '${e.key} 강도 ${e.value}/10').join(', ');
      buffer.writeln('통증 부위: $painDesc.');
    } else {
      buffer.writeln('현재 통증 부위 없음.');
    }
    return buffer.toString();
  }

  static String _fallbackSummary(
      SquatAnalysisResult analysis, Map<String, int> painByArea) {
    final parts = <String>[];
    parts.add('이번 스쿼트 종합 점수는 ${analysis.overallScore.toStringAsFixed(0)}점이며 '
        '무릎 통증 위험도는 ${analysis.riskLevel.emoji} ${analysis.riskLevel.label}입니다.');
    if (analysis.detectedProblems.isNotEmpty) {
      parts.add('아래 추천 운동으로 자세를 보완해 보세요.');
    } else {
      parts.add('전반적으로 안정적인 자세를 유지하고 있습니다.');
    }
    return parts.join(' ');
  }
}
