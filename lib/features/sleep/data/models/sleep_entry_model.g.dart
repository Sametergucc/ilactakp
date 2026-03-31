// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sleep_entry_model.dart';

class SleepEntryModelAdapter extends TypeAdapter<SleepEntryModel> {
  @override
  final int typeId = 11;

  @override
  SleepEntryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SleepEntryModel(
      id: fields[0] as String,
      sleepStart: fields[1] as DateTime,
      wakeTime: fields[2] as DateTime,
      qualityRating: fields[3] as int,
      notes: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SleepEntryModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.sleepStart)
      ..writeByte(2)
      ..write(obj.wakeTime)
      ..writeByte(3)
      ..write(obj.qualityRating)
      ..writeByte(4)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SleepEntryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
