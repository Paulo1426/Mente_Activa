import 'dart:math';

import '../data/models/mini_game.dart';
import 'game_engine.dart';

typedef MathQuestion = ({String text, int answer, List<int> options});

class MathEngine extends GameEngine {
  MathEngine(super.random);

  static const totalQuestions = 25;
  static const timeLimit = Duration(seconds: 5);
  static const _fast = Duration(seconds: 2);

  late MathQuestion question;
  int _streak = 0;

  /// Multiplicador por aciertos seguidos: ×1, ×2 y como máximo ×3.
  int get combo => _streak.clamp(1, 3);

  @override
  MiniGameType get type => MiniGameType.math;

  // Sube de nivel cada 5 aciertos.
  @override
  int get level => min(5, 1 + correct ~/ 5);

  @override
  bool get isCompleted => correct + mistakes >= totalQuestions;

  MathQuestion generate([int? forLevel]) {
    final (text, answer) = _operation(forLevel ?? level);
    final distractors = [
      for (final d in [1, -1, 2, -2, 10, -10])
        if (answer + d >= 0) answer + d,
    ]..shuffle(random);
    return question = (
      text: '$text = ?',
      answer: answer,
      options: [answer, ...distractors.take(3)]..shuffle(random),
    );
  }

  (String, int) _operation(int level) {
    int upTo(int max) => 1 + random.nextInt(max);
    switch (level) {
      case 1 || 2:
        var a = upTo(level == 1 ? 10 : 50);
        var b = upTo(level == 1 ? 10 : 50);
        if (random.nextBool()) return ('$a + $b', a + b);
        if (a < b) (a, b) = (b, a);
        return ('$a − $b', a - b);
      case 3:
        final a = upTo(10), b = upTo(10);
        return ('$a × $b', a * b);
      case 4:
        final a = upTo(10), b = upTo(10);
        return random.nextBool() ? ('$a × $b', a * b) : ('${a * b} ÷ $b', a);
      default:
        final a = upTo(10), b = upTo(10);
        if (random.nextBool()) {
          final c = upTo(10);
          return ('$c + $a × $b', c + a * b);
        }
        // Se resta como mucho a×b para que no dé negativo.
        final c = upTo(min(10, a * b));
        return ('$a × $b − $c', a * b - c);
    }
  }

  /// [input] es null cuando se acaba el tiempo.
  bool validate(int? input, Duration took) {
    final ok = input == question.answer;
    if (ok) {
      correct++;
      _streak++;
      addScore((10 + (took < _fast ? 5 : 0)) * combo);
    } else {
      mistakes++;
      lives--;
      _streak = 0;
    }
    return ok;
  }
}
