// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_message_model.dart';

class AiMessageModelAdapter extends TypeAdapter<AiMessageModel> {
  @override
  final int typeId = 16;

  @override
  AiMessageModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AiMessageModel(
      id: fields[0] as String,
      content: fields[1] as String,
      isUser: fields[2] as bool,
      timestamp: fields[3] as DateTime,
      isError: fields[4] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, AiMessageModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.isUser)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.isError);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AiMessageModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
