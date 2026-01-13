import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/models.dart';
import '../../data/services/local_storage_service.dart';
import '../../data/services/mock_api_service.dart';
import '../../data/repositories/future_self_repository_impl.dart';
import '../../domain/repositories/future_self_repository.dart';
import '../../core/constants/app_constants.dart';

// ============ Service Providers ============

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final mockApiServiceProvider = Provider<MockApiService>((ref) {
  return MockApiService();
});

final repositoryProvider = Provider<FutureSelfRepository>((ref) {
  return FutureSelfRepositoryImpl(
    localStorage: ref.watch(localStorageServiceProvider),
    apiService: ref.watch(mockApiServiceProvider),
  );
});

// ============ Settings Provider ============

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(repositoryProvider));
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  final FutureSelfRepository _repository;

  SettingsNotifier(this._repository) : super(_repository.getSettings());

  Future<void> toggleDarkMode() async {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    await _repository.saveSettings(state);
  }

  Future<void> toggleHaptics() async {
    state = state.copyWith(hapticsEnabled: !state.hapticsEnabled);
    await _repository.saveSettings(state);
  }

  Future<void> toggleRoastModeDefault() async {
    state = state.copyWith(roastModeDefault: !state.roastModeDefault);
    await _repository.saveSettings(state);
  }

  Future<void> toggleExportWatermark() async {
    state = state.copyWith(exportWatermark: !state.exportWatermark);
    await _repository.saveSettings(state);
  }

  Future<void> setDefaultTone(int toneIndex) async {
    state = state.copyWith(defaultToneIndex: toneIndex);
    await _repository.saveSettings(state);
  }

  Future<void> setPro(bool isPro) async {
    state = state.copyWith(isPro: isPro);
    await _repository.saveSettings(state);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingComplete: true);
    await _repository.saveSettings(state);
  }

  void refresh() {
    state = _repository.getSettings();
  }
}

// ============ Profile Provider ============

final profileProvider =
    StateNotifierProvider<ProfileNotifier, UserProfile?>((ref) {
  return ProfileNotifier(ref.watch(repositoryProvider));
});

class ProfileNotifier extends StateNotifier<UserProfile?> {
  final FutureSelfRepository _repository;

  ProfileNotifier(this._repository) : super(_repository.getProfile());

  Future<void> saveProfile(UserProfile profile) async {
    await _repository.saveProfile(profile);
    state = profile;
  }

  Future<void> updateProfile({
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
  }) async {
    final current = state ?? UserProfile(id: const Uuid().v4(), createdAt: DateTime.now());
    final updated = current.copyWith(
      name: name,
      currentGoal: currentGoal,
      biggestFear: biggestFear,
      topValues: topValues,
      habitToChange: habitToChange,
      photoPath: photoPath,
      avatarUrl: avatarUrl,
      vibeIndex: vibeIndex,
      styleIndex: styleIndex,
      toneIndex: toneIndex,
      generatedBio: generatedBio,
      updatedAt: DateTime.now(),
    );
    await _repository.saveProfile(updated);
    state = updated;
  }

  Future<void> deleteProfile() async {
    await _repository.deleteProfile();
    state = null;
  }

  void refresh() {
    state = _repository.getProfile();
  }
}

// ============ Chat Provider ============

final chatProvider =
    StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref.watch(repositoryProvider));
});

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? streamingMessageId;
  final ChatTone currentTone;
  final bool roastMode;
  final bool threeChoicesMode;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.streamingMessageId,
    this.currentTone = ChatTone.kind,
    this.roastMode = false,
    this.threeChoicesMode = false,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? streamingMessageId,
    ChatTone? currentTone,
    bool? roastMode,
    bool? threeChoicesMode,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      streamingMessageId: streamingMessageId,
      currentTone: currentTone ?? this.currentTone,
      roastMode: roastMode ?? this.roastMode,
      threeChoicesMode: threeChoicesMode ?? this.threeChoicesMode,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final FutureSelfRepository _repository;
  final _uuid = const Uuid();
  StreamSubscription? _streamSubscription;

  ChatNotifier(this._repository)
      : super(ChatState(messages: _repository.getMessages()));

  void setTone(ChatTone tone) {
    state = state.copyWith(currentTone: tone);
  }

  void toggleRoastMode() {
    state = state.copyWith(roastMode: !state.roastMode);
  }

  void toggleThreeChoicesMode() {
    state = state.copyWith(threeChoicesMode: !state.threeChoicesMode);
  }

  Future<void> sendMessage(String content, {String? imageUrl}) async {
    if (content.trim().isEmpty) return;

    // Check if in three choices mode
    if (state.threeChoicesMode) {
      await _sendThreeChoicesMessage(content);
      return;
    }

    // Create and save user message
    final userMessage = ChatMessage.userMessage(
      id: _uuid.v4(),
      content: content.trim(),
      imageUrl: imageUrl,
    );

    await _repository.saveMessage(userMessage);
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
    );

    // Create placeholder AI message for streaming
    final aiMessageId = _uuid.v4();
    final aiMessage = ChatMessage.aiMessage(
      id: aiMessageId,
      content: '',
      isStreaming: true,
    );

    state = state.copyWith(
      messages: [...state.messages, aiMessage],
      streamingMessageId: aiMessageId,
    );

    // Start streaming response
    final stream = _repository.streamChatReply(
      message: content,
      tone: state.currentTone,
      roastMode: state.roastMode,
    );

    String accumulatedContent = '';

    _streamSubscription = stream.listen(
      (chunk) {
        accumulatedContent = chunk;
        _updateStreamingMessage(aiMessageId, accumulatedContent);
      },
      onDone: () async {
        // Finalize the message
        final finalMessage = ChatMessage.aiMessage(
          id: aiMessageId,
          content: accumulatedContent,
          isStreaming: false,
        );

        await _repository.saveMessage(finalMessage);
        await _repository.incrementMessageCount();

        state = state.copyWith(
          messages: state.messages
              .map((m) => m.id == aiMessageId ? finalMessage : m)
              .toList(),
          isLoading: false,
          streamingMessageId: null,
        );
      },
      onError: (error) {
        state = state.copyWith(
          isLoading: false,
          streamingMessageId: null,
        );
      },
    );
  }

  Future<void> _sendThreeChoicesMessage(String decision) async {
    // Create user message
    final userMessage = ChatMessage.userMessage(
      id: _uuid.v4(),
      content: '🔮 Decision: $decision',
    );

    await _repository.saveMessage(userMessage);
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      threeChoicesMode: false,
    );

    try {
      final response = await _repository.getThreeChoices(decision);

      final aiMessage = ChatMessage.aiMessage(
        id: _uuid.v4(),
        content: '',
        isThreeChoices: true,
        threeChoicesData: _threeChoicesToString(response),
      );

      await _repository.saveMessage(aiMessage);
      await _repository.incrementMessageCount();

      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void _updateStreamingMessage(String id, String content) {
    state = state.copyWith(
      messages: state.messages.map((m) {
        if (m.id == id) {
          return m.copyWith(content: content);
        }
        return m;
      }).toList(),
    );
  }

  Future<void> sendVoiceMessage({
    required String audioPath,
    required String transcript,
  }) async {
    final userMessage = ChatMessage.userMessage(
      id: _uuid.v4(),
      content: transcript,
      isVoiceNote: true,
      audioPath: audioPath,
      transcript: transcript,
    );

    await _repository.saveMessage(userMessage);
    state = state.copyWith(messages: [...state.messages, userMessage]);

    // Send as regular message for AI response
    await sendMessage(transcript);
  }

  void refresh() {
    state = state.copyWith(messages: _repository.getMessages());
  }

  Future<void> clearChat() async {
    await _repository.clearMessages();
    state = state.copyWith(messages: []);
  }

  String _threeChoicesToString(ThreeChoicesResponse response) {
    return '''
OPTION A: ${response.optionA.name}
Best Case: ${response.optionA.bestCase}
Worst Case: ${response.optionA.worstCase}
Likely Case: ${response.optionA.likelyCase}

OPTION B: ${response.optionB.name}
Best Case: ${response.optionB.bestCase}
Worst Case: ${response.optionB.worstCase}
Likely Case: ${response.optionB.likelyCase}

OPTION C: ${response.optionC.name}
Best Case: ${response.optionC.bestCase}
Worst Case: ${response.optionC.worstCase}
Likely Case: ${response.optionC.likelyCase}

MY RECOMMENDATION:
${response.recommendation}

YOUR NEXT 24H ACTION:
${response.next24hAction}
''';
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }
}

// ============ Timeline Provider ============

final timelineProvider =
    StateNotifierProvider<TimelineNotifier, TimelineState>((ref) {
  return TimelineNotifier(ref.watch(repositoryProvider));
});

class TimelineState {
  final List<TimelineMilestone> milestones;
  final bool isLoading;

  const TimelineState({
    this.milestones = const [],
    this.isLoading = false,
  });

  TimelineState copyWith({
    List<TimelineMilestone>? milestones,
    bool? isLoading,
  }) {
    return TimelineState(
      milestones: milestones ?? this.milestones,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class TimelineNotifier extends StateNotifier<TimelineState> {
  final FutureSelfRepository _repository;

  TimelineNotifier(this._repository)
      : super(TimelineState(milestones: _repository.getMilestones()));

  Future<void> extractFromChat() async {
    state = state.copyWith(isLoading: true);

    try {
      await _repository.extractTimelineFromChat();
      state = state.copyWith(
        milestones: _repository.getMilestones(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addMilestone(TimelineMilestone milestone) async {
    await _repository.saveMilestone(milestone);
    state = state.copyWith(milestones: _repository.getMilestones());
  }

  Future<void> updateMilestone(TimelineMilestone milestone) async {
    await _repository.updateMilestone(milestone);
    state = state.copyWith(milestones: _repository.getMilestones());
  }

  Future<void> deleteMilestone(String id) async {
    await _repository.deleteMilestone(id);
    state = state.copyWith(milestones: _repository.getMilestones());
  }

  void refresh() {
    state = state.copyWith(milestones: _repository.getMilestones());
  }
}

// ============ Memories Provider ============

final memoriesProvider =
    StateNotifierProvider<MemoriesNotifier, MemoriesState>((ref) {
  return MemoriesNotifier(ref.watch(repositoryProvider));
});

class MemoriesState {
  final List<MemoryCard> memories;
  final bool isLoading;

  const MemoriesState({
    this.memories = const [],
    this.isLoading = false,
  });

  MemoriesState copyWith({
    List<MemoryCard>? memories,
    bool? isLoading,
  }) {
    return MemoriesState(
      memories: memories ?? this.memories,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class MemoriesNotifier extends StateNotifier<MemoriesState> {
  final FutureSelfRepository _repository;

  MemoriesNotifier(this._repository)
      : super(MemoriesState(memories: _repository.getMemories()));

  Future<void> extractFromChat() async {
    state = state.copyWith(isLoading: true);

    try {
      await _repository.extractMemoriesFromChat();
      state = state.copyWith(
        memories: _repository.getMemories(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> toggleMemory(String id) async {
    final memory = state.memories.firstWhere((m) => m.id == id);
    final updated = memory.copyWith(
      isEnabled: !memory.isEnabled,
      updatedAt: DateTime.now(),
    );
    await _repository.updateMemory(updated);
    state = state.copyWith(memories: _repository.getMemories());
  }

  Future<void> updateMemoryContent(String id, String content) async {
    final memory = state.memories.firstWhere((m) => m.id == id);
    final updated = memory.copyWith(content: content, updatedAt: DateTime.now());
    await _repository.updateMemory(updated);
    state = state.copyWith(memories: _repository.getMemories());
  }

  Future<void> deleteMemory(String id) async {
    await _repository.deleteMemory(id);
    state = state.copyWith(memories: _repository.getMemories());
  }

  void refresh() {
    state = state.copyWith(memories: _repository.getMemories());
  }
}

// ============ Letters Provider ============

final lettersProvider =
    StateNotifierProvider<LettersNotifier, LettersState>((ref) {
  return LettersNotifier(ref.watch(repositoryProvider));
});

class LettersState {
  final List<Letter> letters;
  final bool isLoading;
  final Letter? currentLetter;

  const LettersState({
    this.letters = const [],
    this.isLoading = false,
    this.currentLetter,
  });

  LettersState copyWith({
    List<Letter>? letters,
    bool? isLoading,
    Letter? currentLetter,
  }) {
    return LettersState(
      letters: letters ?? this.letters,
      isLoading: isLoading ?? this.isLoading,
      currentLetter: currentLetter ?? this.currentLetter,
    );
  }
}

class LettersNotifier extends StateNotifier<LettersState> {
  final FutureSelfRepository _repository;

  LettersNotifier(this._repository)
      : super(LettersState(letters: _repository.getLetters()));

  Future<void> generateLetter(LetterType type, {String? context}) async {
    state = state.copyWith(isLoading: true);

    try {
      final letter = await _repository.generateLetter(type, context: context);
      state = state.copyWith(
        letters: _repository.getLetters(),
        isLoading: false,
        currentLetter: letter,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> markAsRead(String id) async {
    final letter = state.letters.firstWhere((l) => l.id == id);
    final updated = letter.copyWith(isRead: true);
    await _repository.updateLetter(updated);
    state = state.copyWith(letters: _repository.getLetters());
  }

  Future<void> deleteLetter(String id) async {
    await _repository.deleteLetter(id);
    state = state.copyWith(letters: _repository.getLetters());
  }

  void setCurrentLetter(Letter? letter) {
    state = state.copyWith(currentLetter: letter);
  }

  void refresh() {
    state = state.copyWith(letters: _repository.getLetters());
  }
}

// ============ Onboarding Provider ============

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier();
});

class OnboardingState {
  final int currentStep;
  final String? currentGoal;
  final String? biggestFear;
  final List<String> selectedValues;
  final String? habitToChange;
  final int? toneIndex;
  final String? photoPath;

  const OnboardingState({
    this.currentStep = 0,
    this.currentGoal,
    this.biggestFear,
    this.selectedValues = const [],
    this.habitToChange,
    this.toneIndex,
    this.photoPath,
  });

  OnboardingState copyWith({
    int? currentStep,
    String? currentGoal,
    String? biggestFear,
    List<String>? selectedValues,
    String? habitToChange,
    int? toneIndex,
    String? photoPath,
  }) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      currentGoal: currentGoal ?? this.currentGoal,
      biggestFear: biggestFear ?? this.biggestFear,
      selectedValues: selectedValues ?? this.selectedValues,
      habitToChange: habitToChange ?? this.habitToChange,
      toneIndex: toneIndex ?? this.toneIndex,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  bool get canProceed {
    switch (currentStep) {
      case 0:
        return currentGoal != null && currentGoal!.isNotEmpty;
      case 1:
        return biggestFear != null && biggestFear!.isNotEmpty;
      case 2:
        return selectedValues.length == 2;
      case 3:
        return habitToChange != null && habitToChange!.isNotEmpty;
      case 4:
        return true; // Tone selection is optional
      default:
        return false;
    }
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState());

  void setCurrentGoal(String goal) {
    state = state.copyWith(currentGoal: goal);
  }

  void setBiggestFear(String fear) {
    state = state.copyWith(biggestFear: fear);
  }

  void toggleValue(String value) {
    final current = List<String>.from(state.selectedValues);
    if (current.contains(value)) {
      current.remove(value);
    } else if (current.length < 2) {
      current.add(value);
    }
    state = state.copyWith(selectedValues: current);
  }

  void setHabitToChange(String habit) {
    state = state.copyWith(habitToChange: habit);
  }

  void setTone(int? index) {
    state = state.copyWith(toneIndex: index);
  }

  void setPhotoPath(String path) {
    state = state.copyWith(photoPath: path);
  }

  void nextStep() {
    if (state.currentStep < 4) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void reset() {
    state = const OnboardingState();
  }
}
