// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'squat_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SquatSessionAdapter extends TypeAdapter<SquatSession> {
  @override
  final int typeId = 0;

  @override
  SquatSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SquatSession(
      dateTime: fields[0] as DateTime,
      overallScore: fields[1] as double,
      kneeAlignmentScore: fields[2] as double,
      backPostureScore: fields[3] as double,
      balanceScore: fields[4] as double,
      depthScore: fields[5] as double,
      riskLevelIndex: fields[6] as int,
      riskExplanation: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SquatSession obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.dateTime)
      ..writeByte(1)
      ..write(obj.overallScore)
      ..writeByte(2)
      ..write(obj.kneeAlignmentScore)
      ..writeByte(3)
      ..write(obj.backPostureScore)
      ..writeByte(4)
      ..write(obj.balanceScore)
      ..writeByte(5)
      ..write(obj.depthScore)
      ..writeByte(6)
      ..write(obj.riskLevelIndex)
      ..writeByte(7)
      ..write(obj.riskExplanation);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SquatSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
