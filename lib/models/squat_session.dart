import 'package:hive/hive.dart';

part 'squat_session.g.dart';

@HiveType(typeId: 0)
class SquatSession extends HiveObject {
  @HiveField(0)
  final DateTime dateTime;

  @HiveField(1)
  final double overallScore;

  @HiveField(2)
  final double kneeAlignmentScore;

  @HiveField(3)
  final double backPostureScore;

  @HiveField(4)
  final double balanceScore;

  @HiveField(5)
  final double depthScore;

  /// RiskLevel.index (0=low, 1=medium, 2=high)
  @HiveField(6)
  final int riskLevelIndex;

  @HiveField(7)
  final String riskExplanation;

  SquatSession({
    required this.dateTime,
    required this.overallScore,
    required this.kneeAlignmentScore,
    required this.backPostureScore,
    required this.balanceScore,
    required this.depthScore,
    required this.riskLevelIndex,
    required this.riskExplanation,
  });
}
