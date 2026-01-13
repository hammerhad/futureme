import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 0)
class UserProfile extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? name;

  @HiveField(2)
  final String? currentGoal;

  @HiveField(3)
  final String? biggestFear;

  @HiveField(4)
  final List<String>? topValues;

  @HiveField(5)
  final String? habitToChange;

  @HiveField(6)
  final String? photoPath;

  @HiveField(7)
  final String? avatarUrl;

  @HiveField(8)
  final int vibeIndex;

  @HiveField(9)
  final int styleIndex;

  @HiveField(10)
  final int toneIndex;

  @HiveField(11)
  final String? generatedBio;

  @HiveField(12)
  final DateTime createdAt;

  @HiveField(13)
  final DateTime? updatedAt;

  UserProfile({
    required this.id,
    this.name,
    this.currentGoal,
    this.biggestFear,
    this.topValues,
    this.habitToChange,
    this.photoPath,
    this.avatarUrl,
    this.vibeIndex = 0,
    this.styleIndex = 0,
    this.toneIndex = 0,
    this.generatedBio,
    required this.createdAt,
    this.updatedAt,
  });

  FutureSelfVibe get vibe => FutureSelfVibe.values[vibeIndex];
  AvatarStyle get style => AvatarStyle.values[styleIndex];
  ChatTone? get preferredTone =>
      toneIndex >= 0 && toneIndex < ChatTone.values.length
          ? ChatTone.values[toneIndex]
          : null;

  UserProfile copyWith({
    String? id,
    String? name,
    String? currentGoal,
    String? biggestFear,
    List<String>? topValues,
    String? habitToChange,
    String? photoPath,
    String? avatarUrl,
    int? vibeIndex,
    int? styleIndex,
    int? toneIndex,
    String? generatedBio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      currentGoal: currentGoal ?? this.currentGoal,
      biggestFear: biggestFear ?? this.biggestFear,
      topValues: topValues ?? this.topValues,
      habitToChange: habitToChange ?? this.habitToChange,
      photoPath: photoPath ?? this.photoPath,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      vibeIndex: vibeIndex ?? this.vibeIndex,
      styleIndex: styleIndex ?? this.styleIndex,
      toneIndex: toneIndex ?? this.toneIndex,
      generatedBio: generatedBio ?? this.generatedBio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'currentGoal': currentGoal,
      'biggestFear': biggestFear,
      'topValues': topValues,
      'habitToChange': habitToChange,
      'photoPath': photoPath,
      'avatarUrl': avatarUrl,
      'vibeIndex': vibeIndex,
      'styleIndex': styleIndex,
      'toneIndex': toneIndex,
      'generatedBio': generatedBio,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String?,
      currentGoal: json['currentGoal'] as String?,
      biggestFear: json['biggestFear'] as String?,
      topValues: (json['topValues'] as List?)?.cast<String>(),
      habitToChange: json['habitToChange'] as String?,
      photoPath: json['photoPath'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      vibeIndex: json['vibeIndex'] as int? ?? 0,
      styleIndex: json['styleIndex'] as int? ?? 0,
      toneIndex: json['toneIndex'] as int? ?? 0,
      generatedBio: json['generatedBio'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  factory UserProfile.empty() {
    return UserProfile(
      id: '',
      createdAt: DateTime.now(),
    );
  }
}
