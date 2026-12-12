import 'dart:math';

import '../data/models/mini_game.dart';
import 'game_engine.dart';

enum TileShape { circle, square, arrow }

typedef Tile = ({TileShape shape, int color, int degrees});

class AttentionEngine extends GameEngine {
  AttentionEngine(super.random);

  static const totalGrids = 15;
  // Solo en el nivel 5.
  static const timeLimit = Duration(seconds: 6);

  static const _blue = 0xFF1D4ED8;
  static const _lightBlue = 0xFF4F8DF7;
  static const _orange = 0xFFF97316;

  int oddIndex = 0;

  @override
  MiniGameType get type => MiniGameType.attention;

  // Sube de nivel cada 3 aciertos.
  @override
  int get level => min(5, 1 + correct ~/ 3);

  @override
  bool get isCompleted => correct + mistakes >= totalGrids;

  bool get isTimed => level == 5;

  /// Cuadrícula de lado nivel+2 con exactamente una figura distinta.
  List<Tile> generate() {
    Tile tile(TileShape shape, [int color = _blue, int degrees = 0]) =>
        (shape: shape, color: color, degrees: degrees);
    const circle = TileShape.circle, arrow = TileShape.arrow;
    final (common, odd) = switch (level) {
      1 => (tile(circle), tile(circle, _orange)),
      2 => (tile(circle), tile(circle, _lightBlue)),
      3 => (tile(circle), tile(TileShape.square)),
      4 => (tile(arrow), tile(arrow, _blue, 90)),
      _ => (tile(arrow), tile(arrow, _blue, 25)),
    };
    final size = level + 2;
    oddIndex = random.nextInt(size * size);
    return [for (var i = 0; i < size * size; i++) i == oddIndex ? odd : common];
  }

  /// [index] es null cuando se acaba el tiempo.
  bool validate(int? index, Duration took) {
    final ok = index == oddIndex;
    if (ok) {
      correct++;
      addScore(20 + max(0, 30 - took.inSeconds * 5));
    } else {
      mistakes++;
      addScore(-10);
    }
    return ok;
  }
}
