import 'dart:async';
import 'dart:math';
import '../models/models.dart';
import '../../core/constants/app_constants.dart';

/// Mock API service that simulates AI responses with streaming
/// TODO: Replace with real API implementations (Gemini + Nano Banana Pro)
class MockApiService {
  final _random = Random();

  /// Simulates streaming chat response with delays
  Stream<String> streamChatReply({
    required String message,
    required UserProfile profile,
    required List<MemoryCard> memories,
    required ChatTone tone,
    required bool roastMode,
    required List<ChatMessage> conversationHistory,
  }) async* {
    final responses = _getMockResponses(message, profile, tone, roastMode);
    final response = responses[_random.nextInt(responses.length)];

    // Simulate streaming by yielding chunks
    final words = response.split(' ');
    final buffer = StringBuffer();

    for (int i = 0; i < words.length; i++) {
      buffer.write(words[i]);
      if (i < words.length - 1) buffer.write(' ');

      // Yield accumulated text
      yield buffer.toString();

      // Random delay between 20-60ms per word to simulate streaming
      await Future.delayed(
        Duration(milliseconds: 20 + _random.nextInt(40)),
      );
    }
  }

  /// Get three choices decision analysis
  Future<ThreeChoicesResponse> getThreeChoices(String decision) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    return ThreeChoicesResponse.mock();
  }

  /// Extract timeline milestones from conversation
  Future<List<TimelineMilestone>> extractTimeline(
    List<ChatMessage> messages,
  ) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate mock milestones based on conversation
    final now = DateTime.now();
    return [
      TimelineMilestone(
        id: 'milestone_1',
        title: 'Career breakthrough',
        description: 'Landing that dream role you\'ve been working toward',
        estimatedDate: now.add(const Duration(days: 365 * 2)),
        category: 'career',
        confidence: 'high',
        createdAt: now,
      ),
      TimelineMilestone(
        id: 'milestone_2',
        title: 'Financial milestone',
        description: 'Reaching the savings goal that gives you freedom',
        estimatedDate: now.add(const Duration(days: 365 * 3)),
        category: 'financial',
        confidence: 'medium',
        createdAt: now,
      ),
      TimelineMilestone(
        id: 'milestone_3',
        title: 'Personal growth moment',
        description: 'Finally overcoming that fear that held you back',
        estimatedDate: now.add(const Duration(days: 365)),
        category: 'personal',
        confidence: 'high',
        createdAt: now,
      ),
      TimelineMilestone(
        id: 'milestone_4',
        title: 'Meaningful relationship',
        description: 'A connection that changes how you see yourself',
        estimatedDate: now.add(const Duration(days: 365 * 4)),
        category: 'relationship',
        confidence: 'medium',
        createdAt: now,
      ),
    ];
  }

  /// Extract memories from conversation
  Future<List<MemoryCard>> extractMemories(
    List<ChatMessage> messages,
  ) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final now = DateTime.now();
    return [
      MemoryCard(
        id: 'memory_${now.millisecondsSinceEpoch}',
        content: 'Currently working on an important project',
        category: 'career',
        importance: 'high',
        createdAt: now,
      ),
    ];
  }

  /// Generate a letter
  Future<Letter> generateLetter({
    required UserProfile profile,
    required LetterType letterType,
    String? context,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    return Letter.mock(type: letterType);
  }

  /// Transcribe audio (mock)
  Future<String> transcribeAudio(String audioPath) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return 'This is a mock transcription of the voice note. In production, this would use a real speech-to-text API.';
  }

  /// Generate image (mock - returns placeholder)
  Future<String> generateImage({
    required String prompt,
    required AvatarStyle style,
    required FutureSelfVibe vibe,
  }) async {
    await Future.delayed(const Duration(milliseconds: 2000));
    // Return a placeholder gradient image URL
    // TODO: Replace with Nano Banana Pro API call
    return 'https://placehold.co/512x512/6366F1/FFFFFF/png?text=Future+Vision';
  }

  /// Generate avatar from photo (mock)
  Future<String> generateAvatar({
    required String photoPath,
    required AvatarStyle style,
    required FutureSelfVibe vibe,
  }) async {
    await Future.delayed(const Duration(milliseconds: 2500));
    // TODO: Replace with Nano Banana Pro API call
    return 'https://placehold.co/256x256/8B5CF6/FFFFFF/png?text=Future+You';
  }

  /// Generate text-to-speech audio (mock)
  Future<String> generateSpeech(String text) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    // TODO: Replace with real TTS API
    return '';
  }

  /// Get summary of conversation
  Future<String> summarizeConversation(List<ChatMessage> messages) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return 'A meaningful conversation about goals, challenges, and future possibilities. Key themes: personal growth, decision-making, and building towards dreams.';
  }

  List<String> _getMockResponses(
    String message,
    UserProfile profile,
    ChatTone tone,
    bool roastMode,
  ) {
    final lowerMessage = message.toLowerCase();

    // Roast mode responses
    if (roastMode) {
      return [
        'Oh, you\'re still worried about that? I thought we\'d have figured this out by now, but here we are. Look, I say this with love - stop overthinking it. You\'ve got this, even if you\'re being a little dramatic about it right now.',
        'Ah yes, classic us - asking the big questions while probably procrastinating on something else. But since you asked... let me drop some wisdom from a decade of hindsight.',
        'You know what\'s funny? I remember asking myself the exact same thing. And you know what future me told past me? "Relax." So here I am, telling you the same thing. We really don\'t learn, do we? But seriously, you\'re doing fine.',
      ];
    }

    // Check for specific topics
    if (lowerMessage.contains('career') ||
        lowerMessage.contains('job') ||
        lowerMessage.contains('work')) {
      return _getCareerResponses(tone, profile);
    }

    if (lowerMessage.contains('relationship') ||
        lowerMessage.contains('love') ||
        lowerMessage.contains('dating') ||
        lowerMessage.contains('marry')) {
      return _getRelationshipResponses(tone, profile);
    }

    if (lowerMessage.contains('afraid') ||
        lowerMessage.contains('scared') ||
        lowerMessage.contains('fear') ||
        lowerMessage.contains('anxious')) {
      return _getFearResponses(tone, profile);
    }

    if (lowerMessage.contains('decision') ||
        lowerMessage.contains('choose') ||
        lowerMessage.contains('should i')) {
      return _getDecisionResponses(tone, profile);
    }

    // Default responses
    return _getDefaultResponses(tone, profile);
  }

  List<String> _getCareerResponses(ChatTone tone, UserProfile profile) {
    final goal = profile.currentGoal ?? 'your goals';

    switch (tone) {
      case ChatTone.kind:
        return [
          'I know the career path feels uncertain right now. What I can tell you is that the work you\'re putting into $goal matters more than you realize. Stay patient with yourself.',
          'From where I stand, the skills you\'re building now become foundations for opportunities you can\'t even see yet. Trust the process, even when it feels slow.',
        ];
      case ChatTone.blunt:
        return [
          'Here\'s the truth: Your career will have ups and downs. What matters is that you keep pushing toward $goal and don\'t let setbacks define you. The path isn\'t straight, but you\'ll get there.',
          'Stop comparing yourself to others. Your timeline is yours. Focus on $goal, put in the work, and the results will follow. I\'ve seen it happen.',
        ];
      case ChatTone.funny:
        return [
          'Ah, career anxiety - my old friend. Look, I won\'t spoil everything, but let\'s just say $goal? You figure it out. There are some plot twists along the way, but the story is good.',
          'Work stress? Welcome to the club that never ends! But seriously, you\'re more capable than you think. $goal is within reach, and the journey there? Actually kind of fun in hindsight.',
        ];
    }
  }

  List<String> _getRelationshipResponses(ChatTone tone, UserProfile profile) {
    switch (tone) {
      case ChatTone.kind:
        return [
          'I understand why you\'re thinking about this. Love and connection are fundamental to who we are. What I can tell you is that the most important relationship you\'ll ever have is with yourself. Everything else flows from there.',
          'The heart wants certainty, but the future holds possibilities. What I can share is that the love you give yourself now determines the love you can receive later. Be gentle with your heart.',
        ];
      case ChatTone.blunt:
        return [
          'I can\'t tell you who you\'ll end up with - that depends on choices you haven\'t made yet. What I can say is: don\'t settle for less than you deserve, and don\'t wait for perfection to be happy.',
          'Here\'s what matters: Are you becoming someone you\'d want to be with? Focus on that. The right people show up when you\'re living authentically.',
        ];
      case ChatTone.funny:
        return [
          'Ah, relationship questions! If I told you everything, where\'s the fun in that? Let\'s just say... you learn a lot about what you actually want versus what you think you want.',
          'Love advice from your future self: Stop trying to predict it. Some of the best chapters are the ones you never saw coming. Also, maybe don\'t take relationship advice from those self-help books. Trust me on that one.',
        ];
    }
  }

  List<String> _getFearResponses(ChatTone tone, UserProfile profile) {
    final fear = profile.biggestFear ?? 'the unknown';

    switch (tone) {
      case ChatTone.kind:
        return [
          'I know $fear feels overwhelming right now. But I want you to know that fear doesn\'t disappear - we just learn to walk alongside it. You are braver than you believe.',
          'The fear you\'re feeling is valid. It means you care about something important. But from my perspective, most of what you\'re afraid of either doesn\'t happen or becomes manageable when it does.',
        ];
      case ChatTone.blunt:
        return [
          'Fear of $fear? I get it. But here\'s the reality: you\'re going to face hard things. What matters is not letting fear make your decisions for you. You can handle more than you think.',
          'That fear you\'re carrying? It takes up more space in your mind than it deserves. I\'m not saying ignore it - I\'m saying don\'t let it run the show.',
        ];
      case ChatTone.funny:
        return [
          'Spoiler alert: $fear doesn\'t destroy us. We\'re still here, a decade later, with all our limbs and most of our sanity. Fear has a way of making everything feel bigger than it is.',
          'You know what\'s funny about fear? Looking back, most of the things I was terrified of either didn\'t happen or weren\'t that bad. Our brain is kind of dramatic. Takes after you, honestly.',
        ];
    }
  }

  List<String> _getDecisionResponses(ChatTone tone, UserProfile profile) {
    switch (tone) {
      case ChatTone.kind:
        return [
          'I can feel the weight of this decision in your words. Take a breath. Most decisions aren\'t as permanent as they feel. What matters is that you choose with intention and stay open to adjusting.',
          'You\'re seeking certainty, but life rarely offers that. What I can tell you is: trust yourself. You have good instincts, even when doubt clouds them.',
        ];
      case ChatTone.blunt:
        return [
          'Here\'s the thing about decisions: there\'s rarely a perfect choice. Pick the one that aligns with your values, commit to it, and adjust as needed. Waiting for certainty is its own decision.',
          'Stop looking for someone to tell you what to do. You already know what feels right. The question is whether you\'re brave enough to choose it.',
        ];
      case ChatTone.funny:
        return [
          'Decisions, decisions! If only there was a cheat code... But honestly, you\'re probably overthinking this. Flip a coin - not to decide, but to notice which outcome you\'re hoping for when it\'s in the air.',
          'Plot twist: in 10 years, this decision that feels massive right now? It\'s one of many. You survive all of them. Some even turn out better than expected!',
        ];
    }
  }

  List<String> _getDefaultResponses(ChatTone tone, UserProfile profile) {
    final values = profile.topValues?.join(' and ') ?? 'what matters to you';

    switch (tone) {
      case ChatTone.kind:
        return [
          'Thank you for sharing that with me. From where I stand, a decade of growth has taught me that the path to $values is rarely straight, but always worthwhile.',
          'I hear you. And I want you to know that whatever you\'re going through right now is shaping someone I\'m proud of. Keep going.',
          'That\'s a meaningful thought. The person you\'re becoming is someone worth believing in. Trust the journey.',
        ];
      case ChatTone.blunt:
        return [
          'Here\'s my honest take: focus on $values and let go of what doesn\'t serve that. Life gets simpler when you know your priorities.',
          'You don\'t need me to validate you. You already know what you need to do. The question is whether you\'ll do it.',
          'I could give you a long philosophical answer, but really: do the hard thing, be kind to yourself when it\'s tough, and keep moving forward.',
        ];
      case ChatTone.funny:
        return [
          'Ah, the eternal questions of existence! If I had all the answers, I\'d be a guru instead of just a slightly wiser version of you. But here\'s what I\'ve got...',
          'You know, future me is supposed to be all wise and enlightened, but honestly? I\'m just you with more gray hairs and perspective. What I can say is: you turn out okay.',
          'Here we are, having a heart-to-heart across time. If that\'s not wild, I don\'t know what is. But seriously, $values? You get there. It just takes some plot twists.',
        ];
    }
  }
}
