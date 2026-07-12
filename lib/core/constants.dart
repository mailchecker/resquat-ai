/// 스쿼트 자세 분석에 사용되는 임계값과 가중치.
/// 단안 2D 카메라 기반 근사치이므로 임상 진단용이 아닌 참고용 값이다.
library constants;

class ScoreWeights {
  static const double kneeAlignment = 0.30;
  static const double backPosture = 0.25;
  static const double balance = 0.20;
  static const double depth = 0.25;
}

class AnalysisThresholds {
  /// 무릎 간 거리 / 발목 간 거리 비율. 1.0 이상이면 정렬 양호.
  static const double kneeAnkleRatioIdeal = 1.0;
  static const double kneeAnkleRatioWarn = 0.85;
  static const double kneeAnkleRatioDanger = 0.7;

  /// 상체 기울기(수직축 대비, degree). 낮을수록 좋음.
  static const double trunkLeanIdeal = 30.0;
  static const double trunkLeanMax = 60.0;

  /// 허리 자세 프록시: 어깨-골반-무릎 각도(degree). 클수록(펴짐) 좋음.
  static const double torsoThighAngleIdeal = 100.0;
  static const double torsoThighAngleMin = 50.0;

  /// 스쿼트 깊이: 골반-무릎-발목 각도(degree). 90~110이 평행 스쿼트권.
  static const double depthAngleParallel = 100.0;
  static const double depthAngleShallowMax = 140.0;
  static const double depthAngleTolerance = 40.0;

  /// 위험도 판정: valgus 판정 프레임 비율
  static const double valgusFrameRatioLow = 0.15;
  static const double valgusFrameRatioMedium = 0.40;
}

enum RiskLevel { low, medium, high }

extension RiskLevelLabel on RiskLevel {
  String get emoji {
    switch (this) {
      case RiskLevel.low:
        return '🟢';
      case RiskLevel.medium:
        return '🟡';
      case RiskLevel.high:
        return '🔴';
    }
  }

  String get label {
    switch (this) {
      case RiskLevel.low:
        return '낮음';
      case RiskLevel.medium:
        return '보통';
      case RiskLevel.high:
        return '높음';
    }
  }
}

class HiveBoxNames {
  static const squatSessions = 'squat_sessions';
  static const painRecords = 'pain_records';
  static const papsProfile = 'paps_profile';
}

class SecureStorageKeys {
  static const openAiApiKey = 'openai_api_key';
}
