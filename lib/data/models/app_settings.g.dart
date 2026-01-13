// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 4;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      isDarkMode: fields[0] as bool? ?? true,
      hapticsEnabled: fields[1] as bool? ?? true,
      roastModeDefault: fields[2] as bool? ?? false,
      exportWatermark: fields[3] as bool? ?? true,
      defaultToneIndex: fields[4] as int? ?? 0,
      isPro: fields[5] as bool? ?? false,
      dailyMessageCount: fields[6] as int? ?? 0,
      lastMessageDate: fields[7] as String?,
      avatarGenerationsUsed: fields[8] as int? ?? 0,
      imageGenerationsUsed: fields[9] as int? ?? 0,
      onboardingComplete: fields[10] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.isDarkMode)
      ..writeByte(1)
      ..write(obj.hapticsEnabled)
      ..writeByte(2)
      ..write(obj.roastModeDefault)
      ..writeByte(3)
      ..write(obj.exportWatermark)
      ..writeByte(4)
      ..write(obj.defaultToneIndex)
      ..writeByte(5)
      ..write(obj.isPro)
      ..writeByte(6)
      ..write(obj.dailyMessageCount)
      ..writeByte(7)
      ..write(obj.lastMessageDate)
      ..writeByte(8)
      ..write(obj.avatarGenerationsUsed)
      ..writeByte(9)
      ..write(obj.imageGenerationsUsed)
      ..writeByte(10)
      ..write(obj.onboardingComplete);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
