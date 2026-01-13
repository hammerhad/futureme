import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 4)
class AppSettings extends HiveObject {
  @HiveField(0)
  final bool isDarkMode;

  @HiveField(1)
  final bool hapticsEnabled;

  @HiveField(2)
  final bool roastModeDefault;

  @HiveField(3)
  final bool exportWatermark;

  @HiveField(4)
  final int defaultToneIndex;

  @HiveField(5)
  final bool isPro;

  @HiveField(6)
  final int dailyMessageCount;

  @HiveField(7)
  final String? lastMessageDate;

  @HiveField(8)
  final int avatarGenerationsUsed;

  @HiveField(9)
  final int imageGenerationsUsed;

  @HiveField(10)
  final bool onboardingComplete;

  AppSettings({
    this.isDarkMode = true,
    this.hapticsEnabled = true,
    this.roastModeDefault = false,
    this.exportWatermark = true,
    this.defaultToneIndex = 0,
    this.isPro = false,
    this.dailyMessageCount = 0,
    this.lastMessageDate,
    this.avatarGenerationsUsed = 0,
    this.imageGenerationsUsed = 0,
    this.onboardingComplete = false,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    bool? hapticsEnabled,
    bool? roastModeDefault,
    bool? exportWatermark,
    int? defaultToneIndex,
    bool? isPro,
    int? dailyMessageCount,
    String? lastMessageDate,
    int? avatarGenerationsUsed,
    int? imageGenerationsUsed,
    bool? onboardingComplete,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      roastModeDefault: roastModeDefault ?? this.roastModeDefault,
      exportWatermark: exportWatermark ?? this.exportWatermark,
      defaultToneIndex: defaultToneIndex ?? this.defaultToneIndex,
      isPro: isPro ?? this.isPro,
      dailyMessageCount: dailyMessageCount ?? this.dailyMessageCount,
      lastMessageDate: lastMessageDate ?? this.lastMessageDate,
      avatarGenerationsUsed:
          avatarGenerationsUsed ?? this.avatarGenerationsUsed,
      imageGenerationsUsed: imageGenerationsUsed ?? this.imageGenerationsUsed,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkMode': isDarkMode,
      'hapticsEnabled': hapticsEnabled,
      'roastModeDefault': roastModeDefault,
      'exportWatermark': exportWatermark,
      'defaultToneIndex': defaultToneIndex,
      'isPro': isPro,
      'dailyMessageCount': dailyMessageCount,
      'lastMessageDate': lastMessageDate,
      'avatarGenerationsUsed': avatarGenerationsUsed,
      'imageGenerationsUsed': imageGenerationsUsed,
      'onboardingComplete': onboardingComplete,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      isDarkMode: json['isDarkMode'] as bool? ?? true,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      roastModeDefault: json['roastModeDefault'] as bool? ?? false,
      exportWatermark: json['exportWatermark'] as bool? ?? true,
      defaultToneIndex: json['defaultToneIndex'] as int? ?? 0,
      isPro: json['isPro'] as bool? ?? false,
      dailyMessageCount: json['dailyMessageCount'] as int? ?? 0,
      lastMessageDate: json['lastMessageDate'] as String?,
      avatarGenerationsUsed: json['avatarGenerationsUsed'] as int? ?? 0,
      imageGenerationsUsed: json['imageGenerationsUsed'] as int? ?? 0,
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
    );
  }

  bool get canSendMessage {
    if (isPro) return true;

    final today = DateTime.now().toIso8601String().split('T')[0];
    if (lastMessageDate != today) {
      return true;
    }
    return dailyMessageCount < 10;
  }

  bool get canGenerateAvatar {
    if (isPro) return true;
    return avatarGenerationsUsed < 1;
  }

  bool get canGenerateImage {
    if (isPro) return true;
    return imageGenerationsUsed < 3;
  }

  int get remainingMessages {
    if (isPro) return -1;
    final today = DateTime.now().toIso8601String().split('T')[0];
    if (lastMessageDate != today) {
      return 10;
    }
    return 10 - dailyMessageCount;
  }
}
