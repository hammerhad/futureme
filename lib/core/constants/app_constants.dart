/// App name ideas - 10 alternative names for the app
class NameIdeas {
  static const List<String> names = [
    'FUTURE',           // Current working title
    'Decade',           // Simple, clean - represents the 10-year gap
    'TenYears',         // Direct and memorable
    'ForwardMe',        // Personal, forward-looking
    'Echoes',           // Poetic - messages from the future
    'Meridian',         // The point where future meets present
    'Chronicle',        // Story of your life unfolding
    'Continuum',        // Sci-fi feel, time connection
    'Foresight',        // Wisdom from ahead
    'Parallax',         // Different perspective, same you
  ];

  static const String currentName = 'FUTURE';
}

/// App-wide constants
class AppConstants {
  // App info
  static const String appName = 'FUTURE';
  static const String appTagline = 'Meet yourself, 10 years from now';
  static const String appVersion = '1.0.0';

  // Free tier limits
  static const int freeDailyMessages = 10;
  static const int freeAvatarGenerations = 1;
  static const int freeImageGenerations = 3;

  // Chat settings
  static const int maxConversationHistory = 50;
  static const int memoryCardsLimit = 100;
  static const int streamingDelayMs = 30;

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(milliseconds: 2500);

  // Onboarding
  static const int totalOnboardingSteps = 5;

  // Storage keys
  static const String hiveBoxName = 'future_me_box';
  static const String userProfileKey = 'user_profile';
  static const String conversationKey = 'conversation';
  static const String memoriesKey = 'memories';
  static const String timelineKey = 'timeline';
  static const String settingsKey = 'settings';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String proStatusKey = 'pro_status';
  static const String dailyMessageCountKey = 'daily_message_count';
  static const String lastMessageDateKey = 'last_message_date';
}

/// API configuration
/// TODO: Replace with real API endpoints and move keys to secure backend
class ApiConfig {
  // Gemini API (for chat and structured outputs)
  // TODO: Move to backend - never store in app
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE'; // TODO: Backend injection

  // Nano Banana Pro API (for image generation)
  // TODO: Move to backend - never store in app
  static const String nanoBananaBaseUrl = 'https://api.nanobanana.pro/v1';
  static const String nanoBananaApiKey = 'YOUR_NANO_BANANA_API_KEY_HERE'; // TODO: Backend injection

  // Mock mode
  static const bool useMockApi = true; // TODO: Set to false for production
}

/// Future Self vibes
enum FutureSelfVibe {
  ceo('CEO', 'Confident, driven, business-minded'),
  monk('Calm Monk', 'Peaceful, wise, centered'),
  athlete('Athlete', 'Energetic, disciplined, motivated'),
  artist('Artist', 'Creative, expressive, free-spirited');

  const FutureSelfVibe(this.label, this.description);
  final String label;
  final String description;
}

/// Avatar generation styles
enum AvatarStyle {
  photoreal('Photorealistic', 'Lifelike, detailed'),
  cinematic('Cinematic', 'Movie-like, dramatic lighting'),
  anime('Anime', 'Japanese animation style'),
  illustrated('Illustrated', 'Artistic, hand-drawn feel');

  const AvatarStyle(this.label, this.description);
  final String label;
  final String description;
}

/// Chat tone options
enum ChatTone {
  kind('Kind', 'Supportive and encouraging'),
  blunt('Blunt', 'Direct and honest'),
  funny('Funny', 'Light-hearted with humor');

  const ChatTone(this.label, this.description);
  final String label;
  final String description;
}

/// Letter types
enum LetterType {
  weekly('Weekly Check-in', 'weekly'),
  bigDecision('Big Decision', 'decision'),
  hardTruth('Hard Truth', 'truth'),
  proudOfYou('Proud of You', 'proud');

  const LetterType(this.label, this.id);
  final String label;
  final String id;
}

/// Scene types for image generation
enum SceneType {
  homeIn10Years('Home in 10 Years', 'A cozy, aspirational home interior'),
  officeDesk('Work Desk', 'A productive, inspiring workspace'),
  bigMoment('Big Moment', 'A celebratory achievement scene'),
  weddingVibe('Wedding Vibe', 'A romantic, elegant wedding atmosphere'),
  custom('Custom Scene', 'User-defined visualization');

  const SceneType(this.label, this.promptHint);
  final String label;
  final String promptHint;
}
