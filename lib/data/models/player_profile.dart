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

  /// Une el progreso de este teléfono con el de la nube sin contar nada dos
  /// veces; repetirlo no cambia el resultado.
  PlayerProfile merge(PlayerProfile cloud) {
    String id(GameResult r) => '${r.playedAt.toIso8601String()} ${r.type.name}';
    final known = cloud.history.map(id).toSet();
    // Con el historial lleno, lo anterior a lo que guarda la nube ya se contó.
    final oldest = cloud.history.length < maxHistory
        ? null
        : cloud.history.first.playedAt;
    final fresh = [
      for (final r in history)
        if (!known.contains(id(r)) &&
            (oldest == null || r.playedAt.isAfter(oldest)))
          r,
    ];
    final all = [...cloud.history, ...fresh]
      ..sort((a, b) => a.playedAt.compareTo(b.playedAt));

    // Racha: manda el último entrenamiento; si las dos rachas se tocan, se
    // juntan.
    var last = lastTraining;
    var streak = streakDays;
    var other = cloud.lastTraining;
    var otherStreak = cloud.streakDays;
    if (last == null || (other != null && _day(other) > _day(last))) {
      (last, other) = (other, last);
      (streak, otherStreak) = (otherStreak, streak);
    }
    if (last != null && other != null) {
      final start = _day(last) - streak + 1;
      if (_day(other) >= start - 1) {
        streak = max(streak, _day(last) - (_day(other) - otherStreak + 1) + 1);
      }
    }

    return PlayerProfile(
      totalScore: max(
        totalScore,
        cloud.totalScore +
            fresh.fold(0, (sum, r) => sum + calculateBrainScore(r)),
      ),
      streakDays: streak,
      lastTraining: last,
      bestStreak: max(streak, max(bestStreak, cloud.bestStreak)),
      coins: max(coins, cloud.coins),
      bestScores: {
        ...cloud.bestScores,
        for (final e in bestScores.entries)
          e.key: max(e.value, cloud.bestScores[e.key] ?? 0),
      },
      history: all.sublist(max(0, all.length - maxHistory)),
    );
  }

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
