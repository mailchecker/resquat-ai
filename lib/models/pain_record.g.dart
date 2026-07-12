// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pain_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PainRecordAdapter extends TypeAdapter<PainRecord> {
  @override
  final int typeId = 1;

  @override
  PainRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PainRecord(
      dateTime: fields[0] as DateTime,
      areaIndex: fields[1] as int,
      severity: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, PainRecord obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.dateTime)
      ..writeByte(1)
      ..write(obj.areaIndex)
      ..writeByte(2)
      ..write(obj.severity);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PainRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
