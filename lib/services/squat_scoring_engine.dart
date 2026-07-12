import '../core/constants.dart';
import '../data/exercise_library.dart';
import 'pose_analysis_service.dart';

class SquatAnalysisResult {
  final double overallScore;
  final double kneeAlignmentScore;
  final double backPostureScore;
  final double balanceScore;
  final double depthScore;
  final RiskLevel riskLevel;
  final String riskExplanation;
  final List<ProblemType> detectedProblems;

  SquatAnalysisResult({
    required this.overallScore,
    required this.kneeAlignmentScore,
    required this.backPostureScore,
    required this.balanceScore,
    required this.depthScore,
    required this.riskLevel,
    required this.riskExplanation,
    required this.detectedProblems,
  });
}

/// 촬영 중 수집된 프레임 지표 버퍼를 집계해 최종 점수/위험도를 산출한다.
class SquatScoringEngine {
  /// 프레임 중 무릎 각도가 최소인(가장 깊이 앉은) 지점을 "바텀 프레임"으로 보고
  /// 해당 프레임과 전체 프레임 통계를 함께 사용해 점수를 계산한다.
  static SquatAnalysisResult evaluate(List<FrameMetrics> frames) {
    if (frames.isEmpty) {
      return SquatAnalysisResult(
        overallScore: 0,
        kneeAlignmentScore: 0,
        backPostureScore: 0,
        balanceScore: 0,
        depthScore: 0,
        riskLevel: RiskLevel.medium,
        riskExplanation: '분석할 수 있는 자세 데이터가 충분하지 않습니다. 카메라 각도를 조정해 다시 촬영해 주세요.',
        detectedProblems: const [],
      );
    }

    final bottomFrame =
        frames.reduce((a, b) => a.kneeAngle < b.kneeAngle ? a : b);

    // 1) 무릎 정렬 (valgus) - 바텀 프레임 비율 기반
    final kneeAlignmentScore = _scoreFromRatio(
      bottomFrame.kneeAnkleRatio,
      ideal: AnalysisThresholds.kneeAnkleRatioIdeal,
      warn: AnalysisThresholds.kneeAnkleRatioWarn,
      danger: AnalysisThresholds.kneeAnkleRatioDanger,
    );

    // 2) 허리 자세 (torsoThighAngle, 클수록 좋음)
    final backPostureScore = _scoreHigherIsBetter(
      bottomFrame.torsoThighAngle,
      ideal: AnalysisThresholds.torsoThighAngleIdeal,
      min: AnalysisThresholds.torsoThighAngleMin,
    );

    // 3) 균형 (상체 기울기, 작을수록 좋음)
    final balanceScore = _scoreLowerIsBetter(
      bottomFrame.trunkLeanAngle,
      ideal: AnalysisThresholds.trunkLeanIdeal,
      max: AnalysisThresholds.trunkLeanMax,
    );

    // 4) 스쿼트 깊이 (평행 스쿼트 각도에 근접할수록 좋음)
    final depthScore = _scoreNearTarget(
      bottomFrame.kneeAngle,
      target: AnalysisThresholds.depthAngleParallel,
      tolerance: AnalysisThresholds.depthAngleTolerance,
    );

    final overallScore = kneeAlignmentScore * ScoreWeights.kneeAlignment +
        backPostureScore * ScoreWeights.backPosture +
        balanceScore * ScoreWeights.balance +
        depthScore * ScoreWeights.depth;

    // 위험도: valgus 판정 프레임 비율
    final valgusFrameCount = frames
        .where((f) =>
            f.kneeAnkleRatio < AnalysisThresholds.kneeAnkleRatioWarn)
        .length;
    final valgusRatio = valgusFrameCount / frames.length;

    final RiskLevel risk;
    if (valgusRatio >= AnalysisThresholds.valgusFrameRatioMedium) {
      risk = RiskLevel.high;
    } else if (valgusRatio >= AnalysisThresholds.valgusFrameRatioLow) {
      risk = RiskLevel.medium;
    } else {
      risk = RiskLevel.low;
    }

    final riskExplanation = _riskExplanation(risk, valgusRatio);

    final problems = <ProblemType>[];
    if (kneeAlignmentScore < 75) problems.add(ProblemType.kneeValgus);
    if (backPostureScore < 75) problems.add(ProblemType.excessiveForwardLean);
    if (depthScore < 70) problems.add(ProblemType.shallowDepth);
    if (balanceScore < 70) problems.add(ProblemType.ankleStiffness);

    return SquatAnalysisResult(
      overallScore: overallScore,
      kneeAlignmentScore: kneeAlignmentScore,
      backPostureScore: backPostureScore,
      balanceScore: balanceScore,
      depthScore: depthScore,
      riskLevel: risk,
      riskExplanation: riskExplanation,
      detectedProblems: problems,
    );
  }

  static double _scoreFromRatio(double value,
      {required double ideal, required double warn, required double danger}) {
    if (value >= ideal) return 100;
    if (value <= danger) return 40;
    // 선형 보간 (danger~ideal -> 40~100)
    final t = (value - danger) / (ideal - danger);
    return (40 + t * 60).clamp(0, 100);
  }

  static double _scoreHigherIsBetter(double value,
      {required double ideal, required double min}) {
    if (value >= ideal) return 100;
    if (value <= min) return 30;
    final t = (value - min) / (ideal - min);
    return (30 + t * 70).clamp(0, 100);
  }

  static double _scoreLowerIsBetter(double value,
      {required double ideal, required double max}) {
    if (value <= ideal) return 100;
    if (value >= max) return 30;
    final t = (max - value) / (max - ideal);
    return (30 + t * 70).clamp(0, 100);
  }

  static double _scoreNearTarget(double value,
      {required double target, required double tolerance}) {
    final diff = (value - target).abs();
    if (diff >= tolerance) return 40;
    final t = 1 - (diff / tolerance);
    return (40 + t * 60).clamp(0, 100);
  }

  static String _riskExplanation(RiskLevel risk, double valgusRatio) {
    final pct = (valgusRatio * 100).toStringAsFixed(0);
    switch (risk) {
      case RiskLevel.low:
        return '무릎 정렬이 대체로 안정적으로 유지되었습니다. 현재 자세를 유지하며 운동하세요.';
      case RiskLevel.medium:
        return '전체 동작의 약 $pct%에서 무릎이 안쪽으로 모이는 현상이 관찰되었습니다. '
            '반복되면 슬개골 주변 부담이 증가할 수 있으니 정렬 보조 운동을 함께 병행하는 것이 좋습니다.';
      case RiskLevel.high:
        return '전체 동작의 약 $pct%에서 무릎이 뚜렷하게 안쪽으로 모이는 현상이 반복되었습니다. '
            '슬개골 및 무릎 내측 인대에 부담이 누적될 수 있어 무게를 줄이고 정렬 교정 운동을 우선하는 것을 권장합니다.';
    }
  }
}
