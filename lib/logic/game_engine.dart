import 'dart:math';

import '../data/models/game_result.dart';
import '../data/models/mini_game.dart';

/// Lo común a los tres juegos. Cada motor añade `generate()` y `validate()`.
abstract class GameEngine {
  GameEngine(this.random);

  final Random random;
  int correct = 0;
  int mistakes = 0;
  int lives = 3;
  int _score = 0;
  bool _reviveOffered = false;
  // En las salas no se revive: todos juegan con las mismas vidas.
  bool canRevive = true;

  MiniGameType get type;
  int get level;

  /// Se acabaron las preguntas, rondas o cuadrículas.
  bool get isCompleted;
  bool get isOver => lives <= 0 || isCompleted;

  int getScore() => _score;
  void addScore(int points) => _score = max(0, _score + points);

  /// True una sola vez por partida: sin vidas y con juego por delante.
  bool takeReviveOffer() {
    if (!canRevive || _reviveOffered || lives > 0 || isCompleted) return false;
    return _reviveOffered = true;
  }

  void revive() => lives = 1;

  GameResult result(Duration duration) => GameResult(
    type: type,
    score: getScore(),
    correct: correct,
    mistakes: mistakes,
    duration: duration,
    playedAt: DateTime.now(),
    levelReached: level,
  );
}
