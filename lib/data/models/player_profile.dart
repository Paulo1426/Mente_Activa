import 'dart:math';

import '../../core/score_calculator.dart';
import 'game_result.dart';
import 'mini_game.dart';

// Número de día sin hora ni cambios de horario.
int _day(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

class PlayerProfile {
  const PlayerProfile({
    this.totalScore = 0,
    this.streakDays = 0,
    this.bestStreak = 0,
    this.coins = 0,
    this.lastTraining,
    this.bestScores = const {},
    this.history = const [],
  });

  factory PlayerProfile.fromJson(Map<String, dynamic> json) => PlayerProfile(
    totalScore: json['totalScore'] as int,
    streakDays: json['streakDays'] as int,
    bestStreak: json['bestStreak'] as int,
    coins: json['coins'] as int,
    lastTraining: DateTime.tryParse(json['lastTraining'] as String? ?? ''),
    bestScores: {
      for (final e in (json['bestScores'] as Map<String, dynamic>).entries)
        MiniGameType.values.byName(e.key): e.value as int,
    },
    history: [
      for (final r in json['history'] as List)
        GameResult.fromJson(r as Map<String, dynamic>),
    ],
  );

  static const dailyReward = 10;
  static const maxHistory = 100;

  final int totalScore;
  final int streakDays;
  final int bestStreak;
  final int coins;
  // Último día con el entrenamiento diario completo.
  final DateTime? lastTraining;
  final Map<MiniGameType, int> bestScores;
  final List<GameResult> history;

  /// Racha vigente: se pierde si pasa un día entero sin entrenar.
  int streakOn(DateTime today) =>
      lastTraining == null || _day(today) - _day(lastTraining!) > 1
      ? 0
      : streakDays;

  bool trainedOn(DateTime today) =>
      lastTraining != null && _day(today) <= _day(lastTraining!);

  PlayerProfile addResult(GameResult result) {
    final points = calculateBrainScore(result);
    final all = [...history, result];
    return _copy(
      totalScore: totalScore + points,
      bestScores: {
        ...bestScores,
        result.type: max(points, bestScores[result.type] ?? 0),
      },
      history: all.sublist(max(0, all.length - maxHistory)),
    );
  }

  /// Suma racha y monedas, una sola vez por día.
  PlayerProfile completeDaily(DateTime day) {
    if (trainedOn(day)) return this;
    final streak = streakOn(day) + 1;
    return _copy(
      streakDays: streak,
      bestStreak: max(bestStreak, streak),
      coins: coins + dailyReward,
      lastTraining: day,
    );
  }

  PlayerProfile addCoins(int amount) => _copy(coins: coins + amount);

  PlayerProfile _copy({
    int? totalScore,
    int? streakDays,
    int? bestStreak,
    int? coins,
    DateTime? lastTraining,
    Map<MiniGameType, int>? bestScores,
    List<GameResult>? history,
  }) => PlayerProfile(
    totalScore: totalScore ?? this.totalScore,
    streakDays: streakDays ?? this.streakDays,
    bestStreak: bestStreak ?? this.bestStreak,
    coins: coins ?? this.coins,
    lastTraining: lastTraining ?? this.lastTraining,
    bestScores: bestScores ?? this.bestScores,
    history: history ?? this.history,
  );

  Map<String, Object?> toJson() => {
    'totalScore': totalScore,
    'streakDays': streakDays,
    'bestStreak': bestStreak,
    'coins': coins,
    'lastTraining': lastTraining?.toIso8601String(),
    'bestScores': {for (final e in bestScores.entries) e.key.name: e.value},
    'history': [for (final r in history) r.toJson()],
  };
}
