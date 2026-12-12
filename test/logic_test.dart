import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mente_activa/core/score_calculator.dart';
import 'package:mente_activa/data/models/game_result.dart';
import 'package:mente_activa/data/models/mini_game.dart';
import 'package:mente_activa/data/models/player_profile.dart';
import 'package:mente_activa/data/repositories/rooms_repository.dart';
import 'package:mente_activa/logic/attention_engine.dart';
import 'package:mente_activa/logic/math_engine.dart';
import 'package:mente_activa/logic/memory_engine.dart';

GameResult result({int score = 0, int correct = 0, int mistakes = 0}) =>
    GameResult(
      type: MiniGameType.math,
      score: score,
      correct: correct,
      mistakes: mistakes,
      duration: const Duration(seconds: 40),
      playedAt: DateTime(2026, 1, 1),
      levelReached: 2,
    );

void main() {
  test('cálculo: sin negativos y distractores distintos de la respuesta', () {
    final engine = MathEngine(Random(1));
    for (var level = 1; level <= 5; level++) {
      for (var i = 0; i < 2000; i++) {
        final q = engine.generate(level);
        expect(q.answer, greaterThanOrEqualTo(0), reason: q.text);
        expect(q.options.toSet(), hasLength(4), reason: q.text);
        expect(q.options.where((o) => o == q.answer), hasLength(1));
        expect(q.options.every((o) => o >= 0), isTrue, reason: q.text);
      }
    }
  });

  test('cálculo: combo hasta ×3, vidas y revivir una sola vez', () {
    final engine = MathEngine(Random(2));
    for (var i = 0; i < 4; i++) {
      engine.validate(engine.generate().answer, const Duration(seconds: 3));
    }
    expect(engine.getScore(), 10 + 20 + 30 + 30);
    for (var i = 0; i < 3; i++) {
      engine.generate();
      engine.validate(null, MathEngine.timeLimit);
    }
    expect(engine.isOver, isTrue);
    expect(engine.takeReviveOffer(), isTrue);
    engine.revive();
    expect(engine.isOver, isFalse);
    engine.generate();
    engine.validate(null, MathEngine.timeLimit);
    expect(engine.takeReviveOffer(), isFalse);
  });

  test('memoria: crece de uno en uno, sin repetir seguidas, y termina', () {
    final engine = MemoryEngine(Random(3));
    var length = 2;
    while (!engine.isOver) {
      final sequence = engine.generate();
      expect(sequence, hasLength(length));
      for (var i = 1; i < sequence.length; i++) {
        expect(sequence[i], isNot(sequence[i - 1]));
      }
      expect(sequence.every((c) => c < engine.cells), isTrue);
      for (final cell in sequence) {
        engine.validate(cell, Duration.zero);
      }
      length++;
    }
    expect(length - 1, MemoryEngine.maxLength);
    expect(engine.lives, 3);
  });

  test('atención: siempre exactamente uno diferente, en los 5 niveles', () {
    final engine = AttentionEngine(Random(4));
    final sizes = <int>{};
    while (!engine.isOver) {
      final grid = engine.generate();
      sizes.add(grid.length);
      final common = grid[(engine.oddIndex + 1) % grid.length];
      expect(grid.where((t) => t != common), hasLength(1));
      engine.validate(engine.oddIndex, Duration.zero);
    }
    expect(sizes, {9, 16, 25, 36, 49});
  });

  test('las puntuaciones nunca son negativas', () {
    final engine = AttentionEngine(Random(5));
    engine.generate();
    engine.validate(null, Duration.zero);
    expect(engine.getScore(), 0);
    expect(calculateBrainScore(result()), 0);
    expect(calculateBrainScore(result(mistakes: 3)), 0);
    expect(
      calculateBrainScore(result(score: 100, correct: 3, mistakes: 1)),
      75 + 10,
    );
  });

  test('entrenamiento diario: determinista y con los tres juegos', () {
    final day = DateTime(2026, 3, 15);
    expect(getDailyGames(day), getDailyGames(day));
    expect(getDailyGames(day).toSet(), MiniGameType.values.toSet());
  });

  test('racha: sube una vez al día y se reinicia al saltarse uno', () {
    final monday = DateTime(2026, 3, 2, 23);
    var p = const PlayerProfile().completeDaily(monday);
    p = p.completeDaily(monday);
    expect((p.streakDays, p.coins), (1, 10));
    p = p.completeDaily(DateTime(2026, 3, 3, 1));
    expect(p.streakOn(DateTime(2026, 3, 4)), 2);
    expect(p.streakOn(DateTime(2026, 3, 5)), 0);
    p = p.completeDaily(DateTime(2026, 3, 6));
    expect((p.streakDays, p.bestStreak, p.coins), (1, 2, 30));
  });

  test('el perfil se guarda y se recupera igual', () {
    final p = const PlayerProfile()
        .addResult(result(score: 50, correct: 2))
        .completeDaily(DateTime(2026, 3, 2));
    expect(PlayerProfile.fromJson(p.toJson()).toJson(), p.toJson());
  });

  GameResult at(DateTime when, {int score = 50}) => GameResult(
    type: MiniGameType.math,
    score: score,
    correct: 2,
    mistakes: 0,
    duration: const Duration(seconds: 40),
    playedAt: when,
    levelReached: 1,
  );

  test('unir progreso: suma lo nuevo y no cuenta dos veces', () {
    final base = const PlayerProfile().addResult(at(DateTime(2026, 3, 1)));
    final phone = base.addResult(at(DateTime(2026, 3, 2)));
    final cloud = base.addResult(at(DateTime(2026, 3, 3)));
    final merged = phone.merge(cloud);
    expect(merged.totalScore, 3 * 55);
    expect(merged.history, hasLength(3));
    expect(merged.merge(cloud).toJson(), merged.toJson());
    expect(merged.merge(merged).toJson(), merged.toJson());
  });

  test('unir progreso: con el historial recortado no se vuelve a sumar', () {
    var old = const PlayerProfile();
    for (var i = 0; i < 10; i++) {
      old = old.addResult(at(DateTime(2026, 1, 1, i)));
    }
    var cloud = old;
    for (var i = 0; i < PlayerProfile.maxHistory; i++) {
      cloud = cloud.addResult(at(DateTime(2026, 2, 1, 0, i)));
    }
    expect(old.merge(cloud).totalScore, cloud.totalScore);
  });

  test('unir progreso: las rachas que se tocan se juntan', () {
    var cloud = const PlayerProfile();
    for (var day = 1; day <= 5; day++) {
      cloud = cloud.completeDaily(DateTime(2026, 3, day));
    }
    final next = const PlayerProfile().completeDaily(DateTime(2026, 3, 6));
    expect(next.merge(cloud).streakDays, 6);
    expect(cloud.merge(next).streakDays, 6);
    final later = const PlayerProfile().completeDaily(DateTime(2026, 3, 9));
    expect(
      (later.merge(cloud).streakDays, later.merge(cloud).bestStreak),
      (1, 5),
    );
  });

  test('códigos de sala: largo fijo y sin letras confusas', () {
    final random = Random(6);
    for (var i = 0; i < 500; i++) {
      final code = RoomsRepository.newCode(random);
      expect(code, matches(RegExp(r'^[A-HJKMNP-Z2-9]{6}$')));
    }
  });
}
