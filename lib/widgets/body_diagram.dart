import 'package:flutter/material.dart';

import '../models/pain_record.dart';

class _HotSpot {
  final PainArea area;
  final double fx;
  final double fy;
  const _HotSpot(this.area, this.fx, this.fy);
}

const _hotSpots = [
  _HotSpot(PainArea.lowerBack, 0.5, 0.40),
  _HotSpot(PainArea.leftKnee, 0.38, 0.66),
  _HotSpot(PainArea.rightKnee, 0.62, 0.66),
  _HotSpot(PainArea.leftAnkle, 0.38, 0.87),
  _HotSpot(PainArea.rightAnkle, 0.62, 0.87),
];

/// 간단한 정면 인체 실루엣 위에 통증 부위를 탭할 수 있는 다이어그램.
class BodyDiagram extends StatelessWidget {
  final Map<PainArea, int> severities; // 이미 입력된 부위의 강도(1~10)
  final ValueChanged<PainArea> onAreaTap;

  const BodyDiagram({
    super.key,
    required this.severities,
    required this.onAreaTap,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.5,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: [
              CustomPaint(size: size, painter: _BodySilhouettePainter()),
              for (final spot in _hotSpots)
                Positioned(
                  left: spot.fx * size.width - 22,
                  top: spot.fy * size.height - 22,
                  child: _HotSpotButton(
                    area: spot.area,
                    severity: severities[spot.area],
                    onTap: () => onAreaTap(spot.area),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HotSpotButton extends StatelessWidget {
  final PainArea area;
  final int? severity;
  final VoidCallback onTap;

  const _HotSpotButton({required this.area, required this.severity, required this.onTap});

  Color get _color {
    if (severity == null) return Colors.blueGrey.withOpacity(0.35);
    if (severity! >= 7) return Colors.redAccent;
    if (severity! >= 4) return Colors.orangeAccent;
    return Colors.yellow.shade700;
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: area.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          alignment: Alignment.center,
          child: severity != null
              ? Text('$severity', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
              : null,
        ),
      ),
    );
  }
}

class _BodySilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blueGrey.withOpacity(0.25)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // 머리
    canvas.drawCircle(Offset(w * 0.5, h * 0.08), w * 0.12, paint);

    // 목~어깨
    final torso = RRect.fromLTRBR(
      w * 0.28, h * 0.18, w * 0.72, h * 0.55, Radius.circular(w * 0.1),
    );
    canvas.drawRRect(torso, paint);

    // 팔
    canvas.drawRRect(
      RRect.fromLTRBR(w * 0.14, h * 0.20, w * 0.28, h * 0.50, Radius.circular(w * 0.05)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(w * 0.72, h * 0.20, w * 0.86, h * 0.50, Radius.circular(w * 0.05)),
      paint,
    );

    // 골반
    canvas.drawRRect(
      RRect.fromLTRBR(w * 0.30, h * 0.50, w * 0.70, h * 0.60, Radius.circular(w * 0.06)),
      paint,
    );

    // 다리 (좌/우)
    canvas.drawRRect(
      RRect.fromLTRBR(w * 0.32, h * 0.58, w * 0.47, h * 0.95, Radius.circular(w * 0.06)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(w * 0.53, h * 0.58, w * 0.68, h * 0.95, Radius.circular(w * 0.06)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
