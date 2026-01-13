import '../../data/models/models.dart';
import '../../core/constants/app_constants.dart';

/// Abstract repository interface for Future Self features
abstract class FutureSelfRepository {
  // ============ User Profile ============
  UserProfile? getProfile();
  Future<void> saveProfile(UserProfile profile);
  Future<void> deleteProfile();

  // ============ Chat ============
  List<ChatMessage> getMessages();
  Future<void> saveMessage(ChatMessage message);
  Future<void> updateMessage(ChatMessage message);
  Future<void> deleteMessage(String id);
  Future<void> clearMessages();
  Stream<String> streamChatReply({
    required String message,
    required ChatTone tone,
    required bool roastMode,
  });
  Future<ThreeChoicesResponse> getThreeChoices(String decision);

  // ============ Memories ============
  List<MemoryCard> getMemories();
  List<MemoryCard> getEnabledMemories();
  Future<void> saveMemory(MemoryCard memory);
  Future<void> updateMemory(MemoryCard memory);
  Future<void> deleteMemory(String id);
  Future<void> clearMemories();
  Future<List<MemoryCard>> extractMemoriesFromChat();

  // ============ Timeline ============
  List<TimelineMilestone> getMilestones();
  Future<void> saveMilestone(TimelineMilestone milestone);
  Future<void> updateMilestone(TimelineMilestone milestone);
  Future<void> deleteMilestone(String id);
  Future<void> clearMilestones();
  Future<List<TimelineMilestone>> extractTimelineFromChat();

  // ============ Letters ============
  List<Letter> getLetters();
  Future<void> saveLetter(Letter letter);
  Future<void> updateLetter(Letter letter);
  Future<void> deleteLetter(String id);
  Future<void> clearLetters();
  Future<Letter> generateLetter(LetterType type, {String? context});

  // ============ Settings ============
  AppSettings getSettings();
  Future<void> saveSettings(AppSettings settings);

  // ============ Voice & Audio ============
  Future<String> transcribeAudio(String audioPath);
  Future<String> generateSpeech(String text);

  // ============ Images ============
  Future<String> generateAvatar({
    required String photoPath,
    required AvatarStyle style,
    required FutureSelfVibe vibe,
  });
  Future<String> generateSceneImage({
    required String prompt,
    required AvatarStyle style,
    required FutureSelfVibe vibe,
  });

  // ============ Data Management ============
  Future<void> clearAllData();
  Future<String> summarizeConversation();

  // ============ Usage Tracking ============
  Future<void> incrementMessageCount();
  Future<void> incrementAvatarGenerations();
  Future<void> incrementImageGenerations();
}
