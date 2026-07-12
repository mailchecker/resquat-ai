import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// 카메라 프리뷰 위에 인식된 관절(스켈레톤)을 그리는 CustomPainter.
class PosePainter extends CustomPainter {
  final Pose? pose;
  final Size imageSize;
  final bool mirror;

  PosePainter({required this.pose, required this.imageSize, this.mirror = false});

  static const _connections = [
    [PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder],
    [PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip],
    [PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip],
    [PoseLandmarkType.leftHip, PoseLandmarkType.rightHip],
    [PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee],
    [PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle],
    [PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee],
    [PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle],
    [PoseLandmarkType.leftAnkle, PoseLandmarkType.leftFootIndex],
    [PoseLandmarkType.rightAnkle, PoseLandmarkType.rightFootIndex],
    [PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow],
    [PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final currentPose = pose;
    if (currentPose == null || imageSize.width == 0 || imageSize.height == 0) {
      return;
    }

    final scaleX = size.width / imageSize.width;
    final scaleY = size.height / imageSize.height;

    Offset mapPoint(PoseLandmark landmark) {
      final x = mirror ? imageSize.width - landmark.x : landmark.x;
      return Offset(x * scaleX, landmark.y * scaleY);
    }

    final linePaint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final jointPaint = Paint()
      ..color = Colors.orangeAccent
      ..style = PaintingStyle.fill;

    for (final connection in _connections) {
      final a = currentPose.landmarks[connection[0]];
      final b = currentPose.landmarks[connection[1]];
      if (a == null || b == null) continue;
      canvas.drawLine(mapPoint(a), mapPoint(b), linePaint);
    }

    for (final landmark in currentPose.landmarks.values) {
      canvas.drawCircle(mapPoint(landmark), 5, jointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    return oldDelegate.pose != pose || oldDelegate.imageSize != imageSize;
  }
}
