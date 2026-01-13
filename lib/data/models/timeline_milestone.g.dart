// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timeline_milestone.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TimelineMilestoneAdapter extends TypeAdapter<TimelineMilestone> {
  @override
  final int typeId = 3;

  @override
  TimelineMilestone read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TimelineMilestone(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      estimatedDate: fields[3] as DateTime,
      category: fields[4] as String,
      confidence: fields[5] as String? ?? 'medium',
      imageUrl: fields[6] as String?,
      createdAt: fields[7] as DateTime,
      isCompleted: fields[8] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, TimelineMilestone obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.estimatedDate)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.confidence)
      ..writeByte(6)
      ..write(obj.imageUrl)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.isCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimelineMilestoneAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
