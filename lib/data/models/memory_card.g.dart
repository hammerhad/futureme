// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_card.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MemoryCardAdapter extends TypeAdapter<MemoryCard> {
  @override
  final int typeId = 2;

  @override
  MemoryCard read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MemoryCard(
      id: fields[0] as String,
      content: fields[1] as String,
      category: fields[2] as String,
      isEnabled: fields[3] as bool? ?? true,
      createdAt: fields[4] as DateTime,
      updatedAt: fields[5] as DateTime?,
      importance: fields[6] as String? ?? 'medium',
    );
  }

  @override
  void write(BinaryWriter writer, MemoryCard obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.isEnabled)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.importance);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MemoryCardAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
