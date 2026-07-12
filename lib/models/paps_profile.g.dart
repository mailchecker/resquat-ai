// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paps_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PapsProfileAdapter extends TypeAdapter<PapsProfile> {
  @override
  final int typeId = 2;

  @override
  PapsProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PapsProfile(
      flexibility: fields[0] as int,
      strength: fields[1] as int,
      enduranceStrength: fields[2] as int,
      bmiCategoryIndex: fields[3] as int,
      updatedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PapsProfile obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.flexibility)
      ..writeByte(1)
      ..write(obj.strength)
      ..writeByte(2)
      ..write(obj.enduranceStrength)
      ..writeByte(3)
      ..write(obj.bmiCategoryIndex)
      ..writeByte(4)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PapsProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
