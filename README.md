# FUTURE - Your AI Companion from 10 Years Ahead

A premium Flutter app where users chat with their "Future Self" - an AI that acts as the same person, 10 years wiser, providing advice, decision-making help, motivation, and visualization.

## Features

### Core Features
- **Chat with Future Self**: Streaming AI responses with configurable tone (kind, blunt, funny)
- **Roast Mode**: A viral "Future Self Roasts You" toggle for playful sarcasm
- **3 Choices Decision Helper**: Get A/B/C analysis with best/worst/likely outcomes
- **Timeline**: Auto-populated milestones extracted from conversations
- **Memory Cards**: AI-extracted facts about you that persist across conversations
- **Letters from Future You**: Weekly check-ins, big decisions, hard truths, and proud moments

### Premium UI/UX
- Animated gradient backgrounds with parallax
- Skeleton loaders for smooth loading states
- Streaming text animation for AI responses
- Haptic feedback throughout
- Dark-first theme with optional light mode
- Glassmorphic cards and premium buttons

### Monetization
- Free tier: 10 messages/day, 1 avatar, 3 images
- Pro tier: Unlimited everything
- Paywall with pricing options

## Getting Started

### Prerequisites
- Flutter SDK 3.2.0 or higher
- Dart SDK 3.2.0 or higher
- Android Studio / Xcode for platform builds

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd futureme
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Build for Production

**Android:**
```bash
flutter build apk --release
# or for app bundle
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # MaterialApp configuration
├── core/
│   ├── constants/            # App constants, name ideas, enums
│   ├── theme/                # Theme, colors, typography
│   ├── utils/                # Extensions, haptics, prompt builder
│   └── widgets/              # Reusable UI components
├── data/
│   ├── models/               # Data models with Hive adapters
│   ├── repositories/         # Repository implementations
│   └── services/             # API and storage services
├── domain/
│   └── repositories/         # Repository interfaces
├── presentation/
│   ├── providers/            # Riverpod state management
│   ├── screens/              # All app screens
│   └── widgets/              # Screen-specific widgets
└── router/
    └── app_router.dart       # go_router configuration
```

## API Configuration

**TODO: Before production, replace mock APIs with real implementations.**

### Gemini API (Chat & Structured Outputs)
Location: `lib/core/constants/app_constants.dart`
```dart
static const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE';
```

### Nano Banana Pro API (Image Generation)
Location: `lib/core/constants/app_constants.dart`
```dart
static const String nanoBananaApiKey = 'YOUR_NANO_BANANA_API_KEY_HERE';
```

**Important:** Never store API keys in the app for production. Move to a backend service that handles API calls and inject keys server-side.

## Alternative App Names

The app includes 10 alternative name ideas in `lib/core/constants/app_constants.dart`:

1. **FUTURE** (current)
2. **Decade**
3. **TenYears**
4. **ForwardMe**
5. **Echoes**
6. **Meridian**
7. **Chronicle**
8. **Continuum**
9. **Foresight**
10. **Parallax**

## Tech Stack

- **State Management:** Riverpod
- **Navigation:** go_router
- **Networking:** Dio (ready for real API integration)
- **Local Storage:** Hive
- **Animations:** flutter_animate
- **UI:** Custom glassmorphic components, shimmer loading

## Mock Mode

The app runs in mock mode by default (`ApiConfig.useMockApi = true`), providing:
- Simulated streaming chat responses
- Placeholder image generation
- Mock timeline and memory extraction
- Demo paywall (enables Pro mode on tap)

Set `useMockApi = false` and implement real API calls for production.

## Screens Implemented

1. ✅ Splash Screen (animated)
2. ✅ Onboarding Flow (5 steps + photo upload)
3. ✅ Chat Screen (streaming, tones, roast mode, 3 choices)
4. ✅ Timeline Screen (milestones with categories)
5. ✅ Profile Screen (identity card, customization)
6. ✅ Memory Cards Screen (toggle/edit/delete)
7. ✅ Letters Screen (generate + view past letters)
8. ✅ Letter Detail Screen
9. ✅ Settings Screen
10. ✅ Paywall Screen
11. ✅ Share Screen (quote cards with styles)

## Privacy

- Users can clear all their data from Settings
- Sensitive information is stored locally only
- Memory extraction respects user privacy by not storing overly sensitive details

## License

MIT License - See LICENSE file for details.

---

Built with ❤️ using Flutter
