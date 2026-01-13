// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'letter.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LetterAdapter extends TypeAdapter<Letter> {
  @override
  final int typeId = 5;

  @override
  Letter read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Letter(
      id: fields[0] as String,
      title: fields[1] as String,
      body: fields[2] as String,
      shortQuote: fields[3] as String,
      letterTypeIndex: fields[4] as int,
      createdAt: fields[5] as DateTime,
      isRead: fields[6] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, Letter obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.body)
      ..writeByte(3)
      ..write(obj.shortQuote)
      ..writeByte(4)
      ..write(obj.letterTypeIndex)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.isRead);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LetterAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
