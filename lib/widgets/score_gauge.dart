import 'package:flutter/material.dart';

class ScoreGauge extends StatelessWidget {
  final String label;
  final double score; // 0~100

  const ScoreGauge({super.key, required this.label, required this.score});

  Color get _color {
    if (score >= 85) return const Color(0xFF3FA34D);
    if (score >= 65) return const Color(0xFFE0A030);
    return const Color(0xFFD9534F);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: (score / 100).clamp(0, 1),
                    strokeWidth: 6,
                    backgroundColor: _color.withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(_color),
                  ),
                  Text(
                    score.toStringAsFixed(0),
                    style: TextStyle(fontWeight: FontWeight.bold, color: _color),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
