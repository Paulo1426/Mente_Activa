import 'mini_game.dart';

class GameResult {
  const GameResult({
    required this.type,
    required this.score,
    required this.correct,
    required this.mistakes,
    required this.duration,
    required this.playedAt,
    required this.levelReached,
  });

  factory GameResult.fromJson(Map<String, dynamic> json) => GameResult(
    type: MiniGameType.values.byName(json['type'] as String),
    score: json['score'] as int,
    correct: json['correct'] as int,
    mistakes: json['mistakes'] as int,
    duration: Duration(milliseconds: json['ms'] as int),
    playedAt: DateTime.parse(json['playedAt'] as String),
    levelReached: json['level'] as int,
  );

  final MiniGameType type;
  final int score;
  final int correct;
  final int mistakes;
  final Duration duration;
  final DateTime playedAt;
  final int levelReached;

  Map<String, Object> toJson() => {
    'type': type.name,
    'score': score,
    'correct': correct,
    'mistakes': mistakes,
    'ms': duration.inMilliseconds,
    'playedAt': playedAt.toIso8601String(),
    'level': levelReached,
  };
}
