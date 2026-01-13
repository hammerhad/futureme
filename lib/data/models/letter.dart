import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'letter.g.dart';

@HiveType(typeId: 5)
class Letter extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String body;

  @HiveField(3)
  final String shortQuote;

  @HiveField(4)
  final int letterTypeIndex;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final bool isRead;

  Letter({
    required this.id,
    required this.title,
    required this.body,
    required this.shortQuote,
    required this.letterTypeIndex,
    required this.createdAt,
    this.isRead = false,
  });

  LetterType get letterType => LetterType.values[letterTypeIndex];

  Letter copyWith({
    String? id,
    String? title,
    String? body,
    String? shortQuote,
    int? letterTypeIndex,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return Letter(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      shortQuote: shortQuote ?? this.shortQuote,
      letterTypeIndex: letterTypeIndex ?? this.letterTypeIndex,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'shortQuote': shortQuote,
      'letterTypeIndex': letterTypeIndex,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory Letter.fromJson(Map<String, dynamic> json) {
    return Letter(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      shortQuote: json['shortQuote'] as String,
      letterTypeIndex: json['letterTypeIndex'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  factory Letter.mock({required LetterType type}) {
    final templates = {
      LetterType.weekly: Letter(
        id: 'mock_weekly',
        title: 'This Week\'s Reflection',
        body: '''Hey,

I know this week has been challenging. I remember weeks like this - where everything felt like it was piling up and the finish line kept moving further away.

But here's what I want you to know: You're building something important right now. Every small step, every difficult conversation, every moment of doubt that you push through - it all adds up.

Ten years from now, I can tell you that the person you're becoming through these struggles is someone I'm genuinely proud of. Keep going.

With patience and pride,
Your Future Self''',
        shortQuote: 'Every small step adds up to something remarkable.',
        letterTypeIndex: 0,
        createdAt: DateTime.now(),
      ),
      LetterType.bigDecision: Letter(
        id: 'mock_decision',
        title: 'About That Decision',
        body: '''I see you standing at this crossroads. I remember this feeling - the weight of choice, the fear of getting it wrong.

Here's the truth I wish someone had told me: There are many right paths. The one you choose becomes right because of how you walk it, not because it was destined to be.

What matters more than the choice itself is:
- That you choose with intention, not just reaction
- That you stay true to what matters most to you
- That you remain open to adjusting as you learn

You can handle whatever comes next. I'm proof of that.

Believing in you,
Future You''',
        shortQuote: 'The path you choose becomes right because of how you walk it.',
        letterTypeIndex: 1,
        createdAt: DateTime.now(),
      ),
      LetterType.hardTruth: Letter(
        id: 'mock_truth',
        title: 'Something You Need to Hear',
        body: '''This isn't easy to write, but you need to hear it.

That thing you've been avoiding? It's not going away. I know because I waited too long to face it, and it only grew bigger in the shadows.

You're stronger than you think. The discomfort of confronting this now is nothing compared to the weight of carrying it for years.

Here's my challenge: This week, take one small step toward what you've been avoiding. Just one. You don't have to solve it all - just start.

I believe in your courage,
Your Future Self''',
        shortQuote: 'The discomfort of now is lighter than the weight of years.',
        letterTypeIndex: 2,
        createdAt: DateTime.now(),
      ),
      LetterType.proudOfYou: Letter(
        id: 'mock_proud',
        title: 'I\'m Proud of You',
        body: '''I need you to know something.

From where I stand, looking back across a decade, I can see all the things you can't see right now. The growth that feels imperceptible to you is visible to me in sharp relief.

I see how hard you're trying. I see the battles you're fighting that no one else knows about. I see the person you're becoming.

You're doing better than you think. The seeds you're planting now will bloom into things that will take your breath away.

Keep being you.

With all my love,
Future You''',
        shortQuote: 'The seeds you plant now will bloom into wonders.',
        letterTypeIndex: 3,
        createdAt: DateTime.now(),
      ),
    };

    return templates[type]!;
  }

  String get letterTypeEmoji {
    switch (letterType) {
      case LetterType.weekly:
        return '📅';
      case LetterType.bigDecision:
        return '🔮';
      case LetterType.hardTruth:
        return '💪';
      case LetterType.proudOfYou:
        return '🌟';
    }
  }
}
