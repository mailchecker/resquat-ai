import 'package:hive/hive.dart';

part 'pain_record.g.dart';

enum PainArea {
  leftKnee,
  rightKnee,
  lowerBack,
  leftAnkle,
  rightAnkle,
}

extension PainAreaLabel on PainArea {
  String get label {
    switch (this) {
      case PainArea.leftKnee:
        return '왼쪽 무릎';
      case PainArea.rightKnee:
        return '오른쪽 무릎';
      case PainArea.lowerBack:
        return '허리';
      case PainArea.leftAnkle:
        return '왼쪽 발목';
      case PainArea.rightAnkle:
        return '오른쪽 발목';
    }
  }
}

@HiveType(typeId: 1)
class PainRecord extends HiveObject {
  @HiveField(0)
  final DateTime dateTime;

  /// PainArea.index
  @HiveField(1)
  final int areaIndex;

  @HiveField(2)
  final int severity; // 1~10

  PainRecord({
    required this.dateTime,
    required this.areaIndex,
    required this.severity,
  });

  PainArea get area => PainArea.values[areaIndex];
}
