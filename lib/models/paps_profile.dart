import 'package:hive/hive.dart';

part 'paps_profile.g.dart';

enum BmiCategory { underweight, normal, overweight, obese }

extension BmiCategoryLabel on BmiCategory {
  String get label {
    switch (this) {
      case BmiCategory.underweight:
        return '저체중';
      case BmiCategory.normal:
        return '정상';
      case BmiCategory.overweight:
        return '과체중';
      case BmiCategory.obese:
        return '비만';
    }
  }
}

@HiveType(typeId: 2)
class PapsProfile extends HiveObject {
  @HiveField(0)
  final int flexibility; // 1~5

  @HiveField(1)
  final int strength; // 1~5

  @HiveField(2)
  final int enduranceStrength; // 1~5 (근지구력)

  /// BmiCategory.index
  @HiveField(3)
  final int bmiCategoryIndex;

  @HiveField(4)
  final DateTime updatedAt;

  PapsProfile({
    required this.flexibility,
    required this.strength,
    required this.enduranceStrength,
    required this.bmiCategoryIndex,
    required this.updatedAt,
  });

  BmiCategory get bmiCategory => BmiCategory.values[bmiCategoryIndex];
}
