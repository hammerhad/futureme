// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 0;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      id: fields[0] as String,
      name: fields[1] as String?,
      currentGoal: fields[2] as String?,
      biggestFear: fields[3] as String?,
      topValues: (fields[4] as List?)?.cast<String>(),
      habitToChange: fields[5] as String?,
      photoPath: fields[6] as String?,
      avatarUrl: fields[7] as String?,
      vibeIndex: fields[8] as int? ?? 0,
      styleIndex: fields[9] as int? ?? 0,
      toneIndex: fields[10] as int? ?? 0,
      generatedBio: fields[11] as String?,
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.currentGoal)
      ..writeByte(3)
      ..write(obj.biggestFear)
      ..writeByte(4)
      ..write(obj.topValues)
      ..writeByte(5)
      ..write(obj.habitToChange)
      ..writeByte(6)
      ..write(obj.photoPath)
      ..writeByte(7)
      ..write(obj.avatarUrl)
      ..writeByte(8)
      ..write(obj.vibeIndex)
      ..writeByte(9)
      ..write(obj.styleIndex)
      ..writeByte(10)
      ..write(obj.toneIndex)
      ..writeByte(11)
      ..write(obj.generatedBio)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
