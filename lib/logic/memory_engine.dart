import '../data/models/mini_game.dart';
import 'game_engine.dart';

enum MemoryTap { good, roundDone, wrong }

class MemoryEngine extends GameEngine {
  MemoryEngine(super.random);

  static const maxLength = 10;
  static const _hesitation = Duration(seconds: 1);

  final _sequence = <int>[];
  int round = 1;
  int _position = 0;
  bool _noHesitation = true;

  @override
  MiniGameType get type => MiniGameType.memory;

  // Dos rondas por nivel; desde el nivel 3 la cuadrícula pasa a 3×3.
  @override
  int get level => 1 + (round - 1) ~/ 2;

  int get cells => level >= 3 ? 9 : 4;

  // La ronda N tiene N+1 casillas.
  @override
  bool get isCompleted => round >= maxLength;

  /// Secuencia de la ronda: conserva la anterior y le añade una casilla,
  /// nunca igual a la que va justo antes. Tras un fallo es la misma.
  List<int> generate() {
    while (_sequence.length < round + 1) {
      var next = random.nextInt(cells - (_sequence.isEmpty ? 0 : 1));
      if (_sequence.isNotEmpty && next >= _sequence.last) next++;
      _sequence.add(next);
    }
    _position = 0;
    _noHesitation = true;
    return List.unmodifiable(_sequence);
  }

  /// [sinceLast] es la pausa desde el toque anterior.
  MemoryTap validate(int cell, Duration sinceLast) {
    if (cell != _sequence[_position]) {
      mistakes++;
      lives--;
      _position = 0;
      return MemoryTap.wrong;
    }
    if (_position > 0 && sinceLast >= _hesitation) _noHesitation = false;
    if (++_position < _sequence.length) return MemoryTap.good;
    correct++;
    addScore(_sequence.length * (_noHesitation ? 15 : 10));
    round++;
    return MemoryTap.roundDone;
  }
}
