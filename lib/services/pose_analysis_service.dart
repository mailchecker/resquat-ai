import 'dart:math';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// 한 프레임에서 추출한 스쿼트 관련 지표.
class FrameMetrics {
  final double kneeAngle; // 좌우 평균 hip-knee-ankle 각도 (degree)
  final double kneeAnkleRatio; // 무릎간 거리 / 발목간 거리
  final double torsoThighAngle; // 어깨-골반-무릎 각도 (degree)
  final double trunkLeanAngle; // 어깨-골반 라인과 수직축 각도 (degree)

  FrameMetrics({
    required this.kneeAngle,
    required this.kneeAnkleRatio,
    required this.torsoThighAngle,
    required this.trunkLeanAngle,
  });
}

class PoseAnalysisService {
  /// Pose에서 필요한 랜드마크가 충분한 신뢰도로 존재하면 FrameMetrics를 계산한다.
  /// 랜드마크 신뢰도가 낮거나 누락되면 null을 반환한다.
  static FrameMetrics? analyze(Pose pose, {double minLikelihood = 0.5}) {
    final lm = pose.landmarks;

    PoseLandmark? get(PoseLandmarkType type) {
      final point = lm[type];
      if (point == null || point.likelihood < minLikelihood) return null;
      return point;
    }

    final leftShoulder = get(PoseLandmarkType.leftShoulder);
    final rightShoulder = get(PoseLandmarkType.rightShoulder);
    final leftHip = get(PoseLandmarkType.leftHip);
    final rightHip = get(PoseLandmarkType.rightHip);
    final leftKnee = get(PoseLandmarkType.leftKnee);
    final rightKnee = get(PoseLandmarkType.rightKnee);
    final leftAnkle = get(PoseLandmarkType.leftAnkle);
    final rightAnkle = get(PoseLandmarkType.rightAnkle);

    if (leftShoulder == null ||
        rightShoulder == null ||
        leftHip == null ||
        rightHip == null ||
        leftKnee == null ||
        rightKnee == null ||
        leftAnkle == null ||
        rightAnkle == null) {
      return null;
    }

    final midShoulder = _midpoint(leftShoulder, rightShoulder);
    final midHip = _midpoint(leftHip, rightHip);

    final leftKneeAngle = _angleAtVertex(leftHip, leftKnee, leftAnkle);
    final rightKneeAngle = _angleAtVertex(rightHip, rightKnee, rightAnkle);
    final kneeAngle = (leftKneeAngle + rightKneeAngle) / 2;

    final kneeDist = _distance(leftKnee, rightKnee);
    final ankleDist = _distance(leftAnkle, rightAnkle);
    final kneeAnkleRatio = ankleDist == 0 ? 1.0 : kneeDist / ankleDist;

    final torsoThighAngle = _angleAtPoints(midShoulder, midHip,
        _midpoint(leftKnee, rightKnee));

    final trunkLeanAngle = _angleFromVertical(midShoulder, midHip);

    return FrameMetrics(
      kneeAngle: kneeAngle,
      kneeAnkleRatio: kneeAnkleRatio,
      torsoThighAngle: torsoThighAngle,
      trunkLeanAngle: trunkLeanAngle,
    );
  }

  static ({double x, double y}) _midpoint(PoseLandmark a, PoseLandmark b) =>
      (x: (a.x + b.x) / 2, y: (a.y + b.y) / 2);

  static double _distance(PoseLandmark a, PoseLandmark b) =>
      sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));

  /// vertex를 기준으로 한 각도 (a-vertex-b), degree 단위.
  static double _angleAtVertex(
      PoseLandmark a, PoseLandmark vertex, PoseLandmark b) {
    final v1 = (x: a.x - vertex.x, y: a.y - vertex.y);
    final v2 = (x: b.x - vertex.x, y: b.y - vertex.y);
    return _angleBetweenVectors(v1, v2);
  }

  static double _angleAtPoints(({double x, double y}) a,
      ({double x, double y}) vertex, ({double x, double y}) b) {
    final v1 = (x: a.x - vertex.x, y: a.y - vertex.y);
    final v2 = (x: b.x - vertex.x, y: b.y - vertex.y);
    return _angleBetweenVectors(v1, v2);
  }

  static double _angleBetweenVectors(
      ({double x, double y}) v1, ({double x, double y}) v2) {
    final dot = v1.x * v2.x + v1.y * v2.y;
    final mag1 = sqrt(v1.x * v1.x + v1.y * v1.y);
    final mag2 = sqrt(v2.x * v2.x + v2.y * v2.y);
    if (mag1 == 0 || mag2 == 0) return 0;
    final cosAngle = (dot / (mag1 * mag2)).clamp(-1.0, 1.0);
    return acos(cosAngle) * 180 / pi;
  }

  /// 어깨중점->골반중점 라인과 수직축(아래방향) 사이 각도.
  static double _angleFromVertical(
      ({double x, double y}) shoulder, ({double x, double y}) hip) {
    final v = (x: hip.x - shoulder.x, y: hip.y - shoulder.y);
    const vertical = (x: 0.0, y: 1.0);
    return _angleBetweenVectors(v, vertical);
  }
}
