// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medication_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MedicationModelAdapter extends TypeAdapter<MedicationModel> {
  @override
  final int typeId = 1;

  @override
  MedicationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MedicationModel(
      id: fields[0] as String,
      name: fields[1] as String,
      dose: fields[2] as String,
      unit: fields[3] as String,
      frequency: fields[4] as String,
      times: (fields[5] as List).cast<String>(),
      startDate: fields[6] as DateTime,
      endDate: fields[7] as DateTime?,
      totalPills: fields[8] as int?,
      remainingPills: fields[9] as int?,
      refillReminderDays: fields[10] as int?,
      notes: fields[11] as String?,
      isActive: fields[12] as bool,
      createdAt: fields[13] as DateTime,
      weekDays: (fields[14] as List?)?.cast<int>(),
    );
  }

  @override
  void write(BinaryWriter writer, MedicationModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.dose)
      ..writeByte(3)
      ..write(obj.unit)
      ..writeByte(4)
      ..write(obj.frequency)
      ..writeByte(5)
      ..write(obj.times)
      ..writeByte(6)
      ..write(obj.startDate)
      ..writeByte(7)
      ..write(obj.endDate)
      ..writeByte(8)
      ..write(obj.totalPills)
      ..writeByte(9)
      ..write(obj.remainingPills)
      ..writeByte(10)
      ..write(obj.refillReminderDays)
      ..writeByte(11)
      ..write(obj.notes)
      ..writeByte(12)
      ..write(obj.isActive)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.weekDays);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MedicationLogModelAdapter extends TypeAdapter<MedicationLogModel> {
  @override
  final int typeId = 2;

  @override
  MedicationLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MedicationLogModel(
      id: fields[0] as String,
      medicationId: fields[1] as String,
      scheduledTime: fields[2] as DateTime,
      takenTime: fields[3] as DateTime?,
      status: fields[4] as String,
      note: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MedicationLogModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.medicationId)
      ..writeByte(2)
      ..write(obj.scheduledTime)
      ..writeByte(3)
      ..write(obj.takenTime)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicationLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
