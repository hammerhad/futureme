import 'package:hive/hive.dart';

part 'memory_card.g.dart';

@HiveType(typeId: 2)
class MemoryCard extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final bool isEnabled;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime? updatedAt;

  @HiveField(6)
  final String importance;

  MemoryCard({
    required this.id,
    required this.content,
    required this.category,
    this.isEnabled = true,
    required this.createdAt,
    this.updatedAt,
    this.importance = 'medium',
  });

  MemoryCard copyWith({
    String? id,
    String? content,
    String? category,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? importance,
  }) {
    return MemoryCard(
      id: id ?? this.id,
      content: content ?? this.content,
      category: category ?? this.category,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      importance: importance ?? this.importance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'category': category,
      'isEnabled': isEnabled,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'importance': importance,
    };
  }

  factory MemoryCard.fromJson(Map<String, dynamic> json) {
    return MemoryCard(
      id: json['id'] as String,
      content: json['content'] as String,
      category: json['category'] as String,
      isEnabled: json['isEnabled'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      importance: json['importance'] as String? ?? 'medium',
    );
  }

  String get categoryIcon {
    switch (category.toLowerCase()) {
      case 'personal':
        return '👤';
      case 'career':
        return '💼';
      case 'relationship':
        return '❤️';
      case 'goal':
        return '🎯';
      case 'fear':
        return '😰';
      case 'preference':
        return '⭐';
      case 'habit':
        return '🔄';
      default:
        return '📝';
    }
  }
}
