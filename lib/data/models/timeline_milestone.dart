import 'package:hive/hive.dart';

part 'timeline_milestone.g.dart';

@HiveType(typeId: 3)
class TimelineMilestone extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final DateTime estimatedDate;

  @HiveField(4)
  final String category;

  @HiveField(5)
  final String confidence;

  @HiveField(6)
  final String? imageUrl;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final bool isCompleted;

  TimelineMilestone({
    required this.id,
    required this.title,
    required this.description,
    required this.estimatedDate,
    required this.category,
    this.confidence = 'medium',
    this.imageUrl,
    required this.createdAt,
    this.isCompleted = false,
  });

  TimelineMilestone copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? estimatedDate,
    String? category,
    String? confidence,
    String? imageUrl,
    DateTime? createdAt,
    bool? isCompleted,
  }) {
    return TimelineMilestone(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedDate: estimatedDate ?? this.estimatedDate,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'estimatedDate': estimatedDate.toIso8601String(),
      'category': category,
      'confidence': confidence,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory TimelineMilestone.fromJson(Map<String, dynamic> json) {
    return TimelineMilestone(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      estimatedDate: DateTime.parse(json['estimatedDate'] as String),
      category: json['category'] as String,
      confidence: json['confidence'] as String? ?? 'medium',
      imageUrl: json['imageUrl'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  String get categoryIcon {
    switch (category.toLowerCase()) {
      case 'career':
        return '💼';
      case 'relationship':
        return '❤️';
      case 'health':
        return '🏃';
      case 'personal':
        return '🌟';
      case 'financial':
        return '💰';
      case 'creative':
        return '🎨';
      default:
        return '📍';
    }
  }

  String get categoryColor {
    switch (category.toLowerCase()) {
      case 'career':
        return '#3B82F6';
      case 'relationship':
        return '#EC4899';
      case 'health':
        return '#10B981';
      case 'personal':
        return '#8B5CF6';
      case 'financial':
        return '#F59E0B';
      case 'creative':
        return '#06B6D4';
      default:
        return '#6B7280';
    }
  }
}
