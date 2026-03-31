// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'body_metric_model.dart';

class BodyMetricModelAdapter extends TypeAdapter<BodyMetricModel> {
  @override
  final int typeId = 7;

  @override
  BodyMetricModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BodyMetricModel(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      weight: fields[2] as double?,
      height: fields[3] as double?,
      bodyFat: fields[4] as double?,
      waist: fields[5] as double?,
      chest: fields[6] as double?,
      arm: fields[7] as double?,
      notes: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, BodyMetricModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.weight)
      ..writeByte(3)
      ..write(obj.height)
      ..writeByte(4)
      ..write(obj.bodyFat)
      ..writeByte(5)
      ..write(obj.waist)
      ..writeByte(6)
      ..write(obj.chest)
      ..writeByte(7)
      ..write(obj.arm)
      ..writeByte(8)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BodyMetricModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
