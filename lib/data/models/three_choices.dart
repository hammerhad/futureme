/// Model for the "3 Choices" decision helper response
class ThreeChoicesResponse {
  final ChoiceOption optionA;
  final ChoiceOption optionB;
  final ChoiceOption optionC;
  final String recommendation;
  final String next24hAction;

  ThreeChoicesResponse({
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.recommendation,
    required this.next24hAction,
  });

  Map<String, dynamic> toJson() {
    return {
      'optionA': optionA.toJson(),
      'optionB': optionB.toJson(),
      'optionC': optionC.toJson(),
      'recommendation': recommendation,
      'next24hAction': next24hAction,
    };
  }

  factory ThreeChoicesResponse.fromJson(Map<String, dynamic> json) {
    return ThreeChoicesResponse(
      optionA: ChoiceOption.fromJson(json['optionA'] as Map<String, dynamic>),
      optionB: ChoiceOption.fromJson(json['optionB'] as Map<String, dynamic>),
      optionC: ChoiceOption.fromJson(json['optionC'] as Map<String, dynamic>),
      recommendation: json['recommendation'] as String,
      next24hAction: json['next24hAction'] as String,
    );
  }

  factory ThreeChoicesResponse.mock() {
    return ThreeChoicesResponse(
      optionA: ChoiceOption(
        name: 'Take the leap',
        bestCase: 'You find fulfillment and success beyond expectations',
        worstCase: 'You learn valuable lessons from the experience',
        likelyCase: 'You grow significantly while facing some challenges',
      ),
      optionB: ChoiceOption(
        name: 'Wait and prepare',
        bestCase: 'You enter the situation fully prepared and confident',
        worstCase: 'The opportunity passes while you were preparing',
        likelyCase: 'You gain clarity but may need to act before feeling ready',
      ),
      optionC: ChoiceOption(
        name: 'Explore alternatives',
        bestCase: 'You discover an even better path you hadn\'t considered',
        worstCase: 'You spend time exploring without finding clarity',
        likelyCase: 'You gain perspective that helps inform your decision',
      ),
      recommendation:
          'From where I stand, Option A has led to more growth. The fear you\'re feeling is normal - I felt it too. But waiting too long cost us more than jumping in.',
      next24hAction:
          'Write down three specific things that excite you about Option A, and three that scare you. The balance will tell you a lot.',
    );
  }
}

class ChoiceOption {
  final String name;
  final String bestCase;
  final String worstCase;
  final String likelyCase;

  ChoiceOption({
    required this.name,
    required this.bestCase,
    required this.worstCase,
    required this.likelyCase,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'bestCase': bestCase,
      'worstCase': worstCase,
      'likelyCase': likelyCase,
    };
  }

  factory ChoiceOption.fromJson(Map<String, dynamic> json) {
    return ChoiceOption(
      name: json['name'] as String,
      bestCase: json['bestCase'] as String,
      worstCase: json['worstCase'] as String,
      likelyCase: json['likelyCase'] as String,
    );
  }
}
