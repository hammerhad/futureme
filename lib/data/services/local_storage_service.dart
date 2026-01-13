import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';
import '../../core/constants/app_constants.dart';

/// Service for local data persistence using Hive
class LocalStorageService {
  static const String _profileBoxName = 'user_profile_box';
  static const String _messagesBoxName = 'messages_box';
  static const String _memoriesBoxName = 'memories_box';
  static const String _milestonesBoxName = 'milestones_box';
  static const String _lettersBoxName = 'letters_box';
  static const String _settingsBoxName = 'settings_box';

  late Box<UserProfile> _profileBox;
  late Box<ChatMessage> _messagesBox;
  late Box<MemoryCard> _memoriesBox;
  late Box<TimelineMilestone> _milestonesBox;
  late Box<Letter> _lettersBox;
  late Box<AppSettings> _settingsBox;

  /// Initialize Hive and register adapters
  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ChatMessageAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(MemoryCardAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(TimelineMilestoneAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(LetterAdapter());
    }

    // Open boxes
    _profileBox = await Hive.openBox<UserProfile>(_profileBoxName);
    _messagesBox = await Hive.openBox<ChatMessage>(_messagesBoxName);
    _memoriesBox = await Hive.openBox<MemoryCard>(_memoriesBoxName);
    _milestonesBox = await Hive.openBox<TimelineMilestone>(_milestonesBoxName);
    _lettersBox = await Hive.openBox<Letter>(_lettersBoxName);
    _settingsBox = await Hive.openBox<AppSettings>(_settingsBoxName);
  }

  // ============ User Profile ============

  UserProfile? getProfile() {
    return _profileBox.get(AppConstants.userProfileKey);
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _profileBox.put(AppConstants.userProfileKey, profile);
  }

  Future<void> deleteProfile() async {
    await _profileBox.delete(AppConstants.userProfileKey);
  }

  // ============ Messages ============

  List<ChatMessage> getMessages() {
    return _messagesBox.values.toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  Future<void> saveMessage(ChatMessage message) async {
    await _messagesBox.put(message.id, message);
  }

  Future<void> updateMessage(ChatMessage message) async {
    await _messagesBox.put(message.id, message);
  }

  Future<void> deleteMessage(String id) async {
    await _messagesBox.delete(id);
  }

  Future<void> clearMessages() async {
    await _messagesBox.clear();
  }

  // ============ Memories ============

  List<MemoryCard> getMemories() {
    return _memoriesBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<MemoryCard> getEnabledMemories() {
    return _memoriesBox.values.where((m) => m.isEnabled).toList();
  }

  Future<void> saveMemory(MemoryCard memory) async {
    await _memoriesBox.put(memory.id, memory);
  }

  Future<void> updateMemory(MemoryCard memory) async {
    await _memoriesBox.put(memory.id, memory);
  }

  Future<void> deleteMemory(String id) async {
    await _memoriesBox.delete(id);
  }

  Future<void> clearMemories() async {
    await _memoriesBox.clear();
  }

  // ============ Timeline Milestones ============

  List<TimelineMilestone> getMilestones() {
    return _milestonesBox.values.toList()
      ..sort((a, b) => a.estimatedDate.compareTo(b.estimatedDate));
  }

  Future<void> saveMilestone(TimelineMilestone milestone) async {
    await _milestonesBox.put(milestone.id, milestone);
  }

  Future<void> updateMilestone(TimelineMilestone milestone) async {
    await _milestonesBox.put(milestone.id, milestone);
  }

  Future<void> deleteMilestone(String id) async {
    await _milestonesBox.delete(id);
  }

  Future<void> clearMilestones() async {
    await _milestonesBox.clear();
  }

  // ============ Letters ============

  List<Letter> getLetters() {
    return _lettersBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveLetter(Letter letter) async {
    await _lettersBox.put(letter.id, letter);
  }

  Future<void> updateLetter(Letter letter) async {
    await _lettersBox.put(letter.id, letter);
  }

  Future<void> deleteLetter(String id) async {
    await _lettersBox.delete(id);
  }

  Future<void> clearLetters() async {
    await _lettersBox.clear();
  }

  // ============ Settings ============

  AppSettings getSettings() {
    return _settingsBox.get(AppConstants.settingsKey) ?? AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _settingsBox.put(AppConstants.settingsKey, settings);
  }

  // ============ Clear All Data ============

  Future<void> clearAllData() async {
    await _profileBox.clear();
    await _messagesBox.clear();
    await _memoriesBox.clear();
    await _milestonesBox.clear();
    await _lettersBox.clear();
    // Keep settings but reset certain fields
    final currentSettings = getSettings();
    await saveSettings(currentSettings.copyWith(
      onboardingComplete: false,
      dailyMessageCount: 0,
      avatarGenerationsUsed: 0,
      imageGenerationsUsed: 0,
    ));
  }
}
