import 'package:hive/hive.dart';

part 'chat_message.g.dart';

@HiveType(typeId: 1)
class ChatMessage extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final bool isUser;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final String? imageUrl;

  @HiveField(5)
  final bool isThreeChoices;

  @HiveField(6)
  final String? threeChoicesData;

  @HiveField(7)
  final bool isLetter;

  @HiveField(8)
  final String? letterData;

  @HiveField(9)
  final bool isVoiceNote;

  @HiveField(10)
  final String? audioPath;

  @HiveField(11)
  final String? transcript;

  @HiveField(12)
  final bool isStreaming;

  @HiveField(13)
  final List<String>? suggestedActions;

  ChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.imageUrl,
    this.isThreeChoices = false,
    this.threeChoicesData,
    this.isLetter = false,
    this.letterData,
    this.isVoiceNote = false,
    this.audioPath,
    this.transcript,
    this.isStreaming = false,
    this.suggestedActions,
  });

  ChatMessage copyWith({
    String? id,
    String? content,
    bool? isUser,
    DateTime? timestamp,
    String? imageUrl,
    bool? isThreeChoices,
    String? threeChoicesData,
    bool? isLetter,
    String? letterData,
    bool? isVoiceNote,
    String? audioPath,
    String? transcript,
    bool? isStreaming,
    List<String>? suggestedActions,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      imageUrl: imageUrl ?? this.imageUrl,
      isThreeChoices: isThreeChoices ?? this.isThreeChoices,
      threeChoicesData: threeChoicesData ?? this.threeChoicesData,
      isLetter: isLetter ?? this.isLetter,
      letterData: letterData ?? this.letterData,
      isVoiceNote: isVoiceNote ?? this.isVoiceNote,
      audioPath: audioPath ?? this.audioPath,
      transcript: transcript ?? this.transcript,
      isStreaming: isStreaming ?? this.isStreaming,
      suggestedActions: suggestedActions ?? this.suggestedActions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'imageUrl': imageUrl,
      'isThreeChoices': isThreeChoices,
      'threeChoicesData': threeChoicesData,
      'isLetter': isLetter,
      'letterData': letterData,
      'isVoiceNote': isVoiceNote,
      'audioPath': audioPath,
      'transcript': transcript,
      'isStreaming': isStreaming,
      'suggestedActions': suggestedActions,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      content: json['content'] as String,
      isUser: json['isUser'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
      imageUrl: json['imageUrl'] as String?,
      isThreeChoices: json['isThreeChoices'] as bool? ?? false,
      threeChoicesData: json['threeChoicesData'] as String?,
      isLetter: json['isLetter'] as bool? ?? false,
      letterData: json['letterData'] as String?,
      isVoiceNote: json['isVoiceNote'] as bool? ?? false,
      audioPath: json['audioPath'] as String?,
      transcript: json['transcript'] as String?,
      isStreaming: json['isStreaming'] as bool? ?? false,
      suggestedActions: (json['suggestedActions'] as List?)?.cast<String>(),
    );
  }

  factory ChatMessage.userMessage({
    required String id,
    required String content,
    String? imageUrl,
    bool isVoiceNote = false,
    String? audioPath,
    String? transcript,
  }) {
    return ChatMessage(
      id: id,
      content: content,
      isUser: true,
      timestamp: DateTime.now(),
      imageUrl: imageUrl,
      isVoiceNote: isVoiceNote,
      audioPath: audioPath,
      transcript: transcript,
    );
  }

  factory ChatMessage.aiMessage({
    required String id,
    required String content,
    String? imageUrl,
    bool isThreeChoices = false,
    String? threeChoicesData,
    bool isLetter = false,
    String? letterData,
    bool isStreaming = false,
    List<String>? suggestedActions,
  }) {
    return ChatMessage(
      id: id,
      content: content,
      isUser: false,
      timestamp: DateTime.now(),
      imageUrl: imageUrl,
      isThreeChoices: isThreeChoices,
      threeChoicesData: threeChoicesData,
      isLetter: isLetter,
      letterData: letterData,
      isStreaming: isStreaming,
      suggestedActions: suggestedActions,
    );
  }
}
