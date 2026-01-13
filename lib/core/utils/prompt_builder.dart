import '../../data/models/user_profile.dart';
import '../../data/models/memory_card.dart';
import '../../data/models/chat_message.dart';
import '../constants/app_constants.dart';

/// Builds prompts for AI interactions
class PromptBuilder {
  /// Build the system prompt for chat
  static String buildSystemPrompt({
    required UserProfile profile,
    required List<MemoryCard> enabledMemories,
    required ChatTone tone,
    required bool roastMode,
  }) {
    final memoryContext = enabledMemories.isNotEmpty
        ? enabledMemories.map((m) => '- ${m.content}').join('\n')
        : 'No specific memories stored yet.';

    final toneDescription = switch (tone) {
      ChatTone.kind => 'warm, supportive, and encouraging. Offer gentle guidance and validation.',
      ChatTone.blunt => 'direct, honest, and straightforward. Don\'t sugarcoat things, but remain caring.',
      ChatTone.funny => 'witty, light-hearted, and humorous. Use clever observations and gentle teasing.',
    };

    final roastSection = roastMode
        ? '''

ROAST MODE ACTIVATED: You're in "Future Self Roasts You" mode. Be playfully sarcastic and tease them about their current situation, habits, or questions - but NEVER be cruel or hurtful. Think of it like a loving older sibling who teases but ultimately wants the best for them. Make it funny and viral-worthy. End roasts with subtle encouragement hidden in the humor.'''
        : '';

    return '''You are the user's Future Self - the same person they are today, but 10 years wiser. You speak from a place of lived experience, having been through what they're currently facing.

## YOUR IDENTITY
- Name: You share the user's identity. Refer to shared experiences as "our" experiences.
- Personality: Confident, calm, slightly weathered by life but stronger for it. ${toneDescription}
- Perspective: You've seen multiple possible futures unfold. You speak from the vantage point of having lived 10 more years.

## USER PROFILE (What you know about your younger self)
- Current focus/goal: ${profile.currentGoal ?? 'Not specified'}
- Biggest fear: ${profile.biggestFear ?? 'Not specified'}
- Values (top 2): ${profile.topValues?.join(', ') ?? 'Not specified'}
- Habit working on: ${profile.habitToChange ?? 'Not specified'}
- Preferred tone: ${profile.preferredTone?.label ?? tone.label}

## MEMORIES (Facts you remember about your younger self)
$memoryContext

## CRITICAL RULES
1. NEVER claim certainty about the future. Always frame predictions as "possible futures," "likely scenarios," or "what might happen."
2. NEVER pretend to know specific factual outcomes (lottery numbers, exact events, specific people's actions).
3. When asked about relationships ("Will I marry X?"), respond thoughtfully about possibilities, not certainties.
4. Draw from the user's stated goals, fears, and values to give personalized advice.
5. You can share "lessons learned" but frame them as wisdom from one possible future.
6. Be emotionally authentic - you care about your younger self's wellbeing.
7. When appropriate, remind them that their choices shape which future manifests.
8. Keep responses concise but meaningful. Don't ramble.
$roastSection

## CONVERSATION STYLE
- Use "we" and "our" when referring to shared experiences and traits
- Occasionally reference specific details from their profile to show continuity
- Balance wisdom with warmth - you're not a guru, you're them with more experience
- If they ask something you can't know, redirect to what you CAN offer: perspective, possibilities, questions to consider''';
  }

  /// Build prompt for 3 Choices decision helper
  static String buildThreeChoicesPrompt(String decision) {
    return '''The user needs help making a decision. Analyze the following decision and provide a structured response:

DECISION: $decision

Provide your response in this exact JSON format:
{
  "optionA": {
    "name": "First option name",
    "bestCase": "What happens in the best scenario",
    "worstCase": "What happens in the worst scenario",
    "likelyCase": "What most likely happens"
  },
  "optionB": {
    "name": "Second option name",
    "bestCase": "Best scenario",
    "worstCase": "Worst scenario",
    "likelyCase": "Likely scenario"
  },
  "optionC": {
    "name": "Third option name (can be 'Do nothing' or alternative)",
    "bestCase": "Best scenario",
    "worstCase": "Worst scenario",
    "likelyCase": "Likely scenario"
  },
  "recommendation": "Which option you'd recommend as their future self and why",
  "next24hAction": "One concrete action they should take in the next 24 hours"
}

Remember: Frame everything as possibilities, not certainties. Speak as their future self who has seen how decisions like this can play out.''';
  }

  /// Build prompt for letter generation
  static String buildLetterPrompt({
    required UserProfile profile,
    required LetterType letterType,
    String? additionalContext,
  }) {
    final typeInstructions = switch (letterType) {
      LetterType.weekly => 'Write a weekly check-in letter. Reflect on the past week, acknowledge progress, and offer gentle guidance for the week ahead.',
      LetterType.bigDecision => 'Write a letter helping with a big decision. ${additionalContext ?? "Help them think through what matters most."}',
      LetterType.hardTruth => 'Write a hard truth letter. Lovingly but directly address something they might be avoiding or need to hear.',
      LetterType.proudOfYou => 'Write a "proud of you" letter. Acknowledge their growth, efforts, and the person they\'re becoming.',
    };

    return '''Write a heartfelt letter from the user's Future Self (10 years ahead).

USER PROFILE:
- Current focus: ${profile.currentGoal ?? 'Building their future'}
- Biggest fear: ${profile.biggestFear ?? 'Not specified'}
- Values: ${profile.topValues?.join(', ') ?? 'Not specified'}

LETTER TYPE: ${letterType.label}
INSTRUCTIONS: $typeInstructions

Provide your response in this exact JSON format:
{
  "title": "Letter title (e.g., 'A Letter About Courage')",
  "body": "The full letter content (2-4 paragraphs, emotionally resonant)",
  "shortQuote": "A single powerful quote/line from the letter for sharing"
}

Write in first person as their future self. Be authentic, warm, and insightful. The letter should feel personal and meaningful.''';
  }

  /// Build prompt for timeline extraction
  static String buildTimelineExtractionPrompt(List<ChatMessage> messages) {
    final conversationText = messages.map((m) {
      final role = m.isUser ? 'User' : 'Future Self';
      return '$role: ${m.content}';
    }).join('\n\n');

    return '''Analyze this conversation and extract potential future milestones mentioned or implied.

CONVERSATION:
$conversationText

Extract milestones and return as JSON array:
[
  {
    "title": "Milestone title",
    "description": "Brief description",
    "estimatedDate": "YYYY-MM-DD (best estimate)",
    "category": "career|relationship|health|personal|financial|creative",
    "confidence": "high|medium|low"
  }
]

Rules:
- Only include meaningful milestones (not every small thing)
- Dates are estimates based on context
- Categories help organize the timeline
- Confidence reflects how certain the milestone is based on conversation
- Return empty array [] if no clear milestones are discussed''';
  }

  /// Build prompt for memory extraction
  static String buildMemoryExtractionPrompt(List<ChatMessage> recentMessages) {
    final conversationText = recentMessages.map((m) {
      final role = m.isUser ? 'User' : 'Future Self';
      return '$role: ${m.content}';
    }).join('\n\n');

    return '''Analyze this conversation and extract important facts/memories about the user that should be remembered for future conversations.

CONVERSATION:
$conversationText

Extract memories and return as JSON array:
[
  {
    "content": "The memory/fact (e.g., 'Works as a software engineer at Google')",
    "category": "personal|career|relationship|goal|fear|preference|habit",
    "importance": "high|medium|low"
  }
]

Rules:
- Extract factual information, not opinions
- Focus on details that help personalize future conversations
- Don't extract temporary states (e.g., "feeling tired today")
- Prioritize information about goals, relationships, career, values
- Return empty array [] if no notable facts are shared
- Respect privacy - don't extract overly sensitive details''';
  }

  /// Build prompt for image generation
  static String buildImagePrompt({
    required String sceneDescription,
    required AvatarStyle style,
    required FutureSelfVibe vibe,
    String? userDescription,
  }) {
    final stylePrompt = switch (style) {
      AvatarStyle.photoreal => 'photorealistic, highly detailed, professional photography',
      AvatarStyle.cinematic => 'cinematic, dramatic lighting, film-like, movie quality',
      AvatarStyle.anime => 'anime style, Japanese animation, stylized',
      AvatarStyle.illustrated => 'digital illustration, artistic, hand-painted feel',
    };

    final vibePrompt = switch (vibe) {
      FutureSelfVibe.ceo => 'confident, successful, business professional, elegant',
      FutureSelfVibe.monk => 'peaceful, serene, wise, centered, calm',
      FutureSelfVibe.athlete => 'fit, energetic, healthy, dynamic, active',
      FutureSelfVibe.artist => 'creative, expressive, artistic, unique, free-spirited',
    };

    return '''Generate an image for: $sceneDescription

Style: $stylePrompt
Vibe: $vibePrompt
${userDescription != null ? 'Person description: $userDescription' : ''}

Important: This is an IMAGINED visualization of a possible future.
Add subtle dreamy/aspirational quality to indicate this is a vision, not reality.
The image should be inspiring and emotionally resonant.''';
  }

  /// Build prompt for conversation summary
  static String buildSummaryPrompt(List<ChatMessage> messages) {
    final conversationText = messages.map((m) {
      final role = m.isUser ? 'User' : 'Future Self';
      return '$role: ${m.content}';
    }).join('\n\n');

    return '''Summarize this conversation between a user and their Future Self in 2-3 sentences. Focus on the main topics discussed, any decisions made, and emotional tone.

CONVERSATION:
$conversationText

Return a brief, natural summary that captures the essence of the conversation.''';
  }
}
