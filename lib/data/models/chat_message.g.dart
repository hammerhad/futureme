// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_message.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ChatMessageAdapter extends TypeAdapter<ChatMessage> {
  @override
  final int typeId = 1;

  @override
  ChatMessage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChatMessage(
      id: fields[0] as String,
      content: fields[1] as String,
      isUser: fields[2] as bool,
      timestamp: fields[3] as DateTime,
      imageUrl: fields[4] as String?,
      isThreeChoices: fields[5] as bool? ?? false,
      threeChoicesData: fields[6] as String?,
      isLetter: fields[7] as bool? ?? false,
      letterData: fields[8] as String?,
      isVoiceNote: fields[9] as bool? ?? false,
      audioPath: fields[10] as String?,
      transcript: fields[11] as String?,
      isStreaming: fields[12] as bool? ?? false,
      suggestedActions: (fields[13] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, ChatMessage obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.isUser)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.imageUrl)
      ..writeByte(5)
      ..write(obj.isThreeChoices)
      ..writeByte(6)
      ..write(obj.threeChoicesData)
      ..writeByte(7)
      ..write(obj.isLetter)
      ..writeByte(8)
      ..write(obj.letterData)
      ..writeByte(9)
      ..write(obj.isVoiceNote)
      ..writeByte(10)
      ..write(obj.audioPath)
      ..writeByte(11)
      ..write(obj.transcript)
      ..writeByte(12)
      ..write(obj.isStreaming)
      ..writeByte(13)
      ..write(obj.suggestedActions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMessageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
