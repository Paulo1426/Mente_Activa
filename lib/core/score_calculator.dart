import 'dart:math';

import '../data/models/game_result.dart';
import '../data/models/mini_game.dart';

int calculateBrainScore(GameResult r) {
  // Sin aciertos no hay bonos: perder enseguida no debe dar puntos.
  if (r.correct == 0) return 0;
  final accuracy = r.correct / (r.correct + r.mistakes);
  final speedBonus = r.duration.inSeconds < 30 ? 20 : 0;
  final levelBonus = r.levelReached * 5;
  return (r.score * accuracy).round() + speedBonus + levelBonus;
}

/// Semilla yyyyMMdd: el entrenamiento de un día es siempre el mismo.
int dailySeed(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

/// Los tres juegos, en un orden que cambia cada día.
List<MiniGameType> getDailyGames(DateTime date) =>
    [...MiniGameType.values]..shuffle(Random(dailySeed(date)));
