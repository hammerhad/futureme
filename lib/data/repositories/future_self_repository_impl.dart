import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../services/mock_api_service.dart';
import '../../domain/repositories/future_self_repository.dart';
import '../../core/constants/app_constants.dart';

/// Implementation of the FutureSelfRepository
class FutureSelfRepositoryImpl implements FutureSelfRepository {
  final LocalStorageService _localStorage;
  final MockApiService _apiService;
  final _uuid = const Uuid();

  FutureSelfRepositoryImpl({
    required LocalStorageService localStorage,
    required MockApiService apiService,
  })  : _localStorage = localStorage,
        _apiService = apiService;

  // ============ User Profile ============

  @override
  UserProfile? getProfile() => _localStorage.getProfile();

  @override
  Future<void> saveProfile(UserProfile profile) =>
      _localStorage.saveProfile(profile);

  @override
  Future<void> deleteProfile() => _localStorage.deleteProfile();

  // ============ Chat ============

  @override
  List<ChatMessage> getMessages() => _localStorage.getMessages();

  @override
  Future<void> saveMessage(ChatMessage message) =>
      _localStorage.saveMessage(message);

  @override
  Future<void> updateMessage(ChatMessage message) =>
      _localStorage.updateMessage(message);

  @override
  Future<void> deleteMessage(String id) => _localStorage.deleteMessage(id);

  @override
  Future<void> clearMessages() => _localStorage.clearMessages();

  @override
  Stream<String> streamChatReply({
    required String message,
    required ChatTone tone,
    required bool roastMode,
  }) {
    final profile = getProfile() ?? UserProfile.empty();
    final memories = getEnabledMemories();
    final history = getMessages().takeLast(10);

    return _apiService.streamChatReply(
      message: message,
      profile: profile,
      memories: memories,
      tone: tone,
      roastMode: roastMode,
      conversationHistory: history,
    );
  }

  @override
  Future<ThreeChoicesResponse> getThreeChoices(String decision) =>
      _apiService.getThreeChoices(decision);

  // ============ Memories ============

  @override
  List<MemoryCard> getMemories() => _localStorage.getMemories();

  @override
  List<MemoryCard> getEnabledMemories() => _localStorage.getEnabledMemories();

  @override
  Future<void> saveMemory(MemoryCard memory) =>
      _localStorage.saveMemory(memory);

  @override
  Future<void> updateMemory(MemoryCard memory) =>
      _localStorage.updateMemory(memory);

  @override
  Future<void> deleteMemory(String id) => _localStorage.deleteMemory(id);

  @override
  Future<void> clearMemories() => _localStorage.clearMemories();

  @override
  Future<List<MemoryCard>> extractMemoriesFromChat() async {
    final messages = getMessages().takeLast(10);
    if (messages.isEmpty) return [];

    final extracted = await _apiService.extractMemories(messages);

    // Save new memories
    for (final memory in extracted) {
      await saveMemory(memory);
    }

    return extracted;
  }

  // ============ Timeline ============

  @override
  List<TimelineMilestone> getMilestones() => _localStorage.getMilestones();

  @override
  Future<void> saveMilestone(TimelineMilestone milestone) =>
      _localStorage.saveMilestone(milestone);

  @override
  Future<void> updateMilestone(TimelineMilestone milestone) =>
      _localStorage.updateMilestone(milestone);

  @override
  Future<void> deleteMilestone(String id) => _localStorage.deleteMilestone(id);

  @override
  Future<void> clearMilestones() => _localStorage.clearMilestones();

  @override
  Future<List<TimelineMilestone>> extractTimelineFromChat() async {
    final messages = getMessages();
    if (messages.isEmpty) return [];

    final extracted = await _apiService.extractTimeline(messages);

    // Save new milestones (avoid duplicates by checking titles)
    final existingTitles = getMilestones().map((m) => m.title).toSet();
    for (final milestone in extracted) {
      if (!existingTitles.contains(milestone.title)) {
        await saveMilestone(milestone);
      }
    }

    return extracted;
  }

  // ============ Letters ============

  @override
  List<Letter> getLetters() => _localStorage.getLetters();

  @override
  Future<void> saveLetter(Letter letter) => _localStorage.saveLetter(letter);

  @override
  Future<void> updateLetter(Letter letter) => _localStorage.updateLetter(letter);

  @override
  Future<void> deleteLetter(String id) => _localStorage.deleteLetter(id);

  @override
  Future<void> clearLetters() => _localStorage.clearLetters();

  @override
  Future<Letter> generateLetter(LetterType type, {String? context}) async {
    final profile = getProfile() ?? UserProfile.empty();
    final letter = await _apiService.generateLetter(
      profile: profile,
      letterType: type,
      context: context,
    );

    final letterWithId = Letter(
      id: _uuid.v4(),
      title: letter.title,
      body: letter.body,
      shortQuote: letter.shortQuote,
      letterTypeIndex: type.index,
      createdAt: DateTime.now(),
    );

    await saveLetter(letterWithId);
    return letterWithId;
  }

  // ============ Settings ============

  @override
  AppSettings getSettings() => _localStorage.getSettings();

  @override
  Future<void> saveSettings(AppSettings settings) =>
      _localStorage.saveSettings(settings);

  // ============ Voice & Audio ============

  @override
  Future<String> transcribeAudio(String audioPath) =>
      _apiService.transcribeAudio(audioPath);

  @override
  Future<String> generateSpeech(String text) =>
      _apiService.generateSpeech(text);

  // ============ Images ============

  @override
  Future<String> generateAvatar({
    required String photoPath,
    required AvatarStyle style,
    required FutureSelfVibe vibe,
  }) =>
      _apiService.generateAvatar(
        photoPath: photoPath,
        style: style,
        vibe: vibe,
      );

  @override
  Future<String> generateSceneImage({
    required String prompt,
    required AvatarStyle style,
    required FutureSelfVibe vibe,
  }) =>
      _apiService.generateImage(
        prompt: prompt,
        style: style,
        vibe: vibe,
      );

  // ============ Data Management ============

  @override
  Future<void> clearAllData() => _localStorage.clearAllData();

  @override
  Future<String> summarizeConversation() async {
    final messages = getMessages();
    if (messages.isEmpty) return '';
    return _apiService.summarizeConversation(messages);
  }

  // ============ Usage Tracking ============

  @override
  Future<void> incrementMessageCount() async {
    final settings = getSettings();
    final today = DateTime.now().toIso8601String().split('T')[0];

    if (settings.lastMessageDate != today) {
      // Reset count for new day
      await saveSettings(settings.copyWith(
        dailyMessageCount: 1,
        lastMessageDate: today,
      ));
    } else {
      await saveSettings(settings.copyWith(
        dailyMessageCount: settings.dailyMessageCount + 1,
      ));
    }
  }

  @override
  Future<void> incrementAvatarGenerations() async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(
      avatarGenerationsUsed: settings.avatarGenerationsUsed + 1,
    ));
  }

  @override
  Future<void> incrementImageGenerations() async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(
      imageGenerationsUsed: settings.imageGenerationsUsed + 1,
    ));
  }
}

extension on List<ChatMessage> {
  List<ChatMessage> takeLast(int n) {
    if (n >= length) return this;
    return sublist(length - n);
  }
}
