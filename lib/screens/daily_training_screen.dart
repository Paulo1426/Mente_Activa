import 'dart:math';

import 'package:flutter/material.dart';

import '../core/score_calculator.dart';
import '../core/services.dart';
import '../data/models/game_result.dart';
import '../data/models/mini_game.dart';
import '../game/attention_game.dart';
import '../game/math_game.dart';
import '../game/memory_game.dart';
import '../logic/attention_engine.dart';
import '../logic/game_engine.dart';
import '../logic/math_engine.dart';
import '../logic/memory_engine.dart';
import '../widgets/account_button.dart';
import '../widgets/liquid_glass/liquid_glass_appbar.dart';
import '../widgets/liquid_glass/liquid_glass_button.dart';
import '../widgets/liquid_glass/liquid_glass_card.dart';
import '../widgets/liquid_glass/liquid_glass_dialog.dart';
import '../widgets/pantalla.dart';
import 'results_screen.dart';

/// El intento en una sala: la semilla común, cómo gastarlo y dónde anotarlo.
typedef RoomAttempt = ({
  int seed,
  Future<bool> Function() start,
  void Function(int score) submit,
});

/// Juega [games] uno tras otro. Con [day] es el entrenamiento diario, con
/// [room] el intento de una sala y sin ninguno una práctica suelta.
class DailyTrainingScreen extends StatefulWidget {
  const DailyTrainingScreen({
    super.key,
    required this.services,
    required this.games,
    this.day,
    this.room,
  });

  final AppServices services;
  final List<MiniGameType> games;
  final DateTime? day;
  final RoomAttempt? room;

  @override
  State<DailyTrainingScreen> createState() => _DailyTrainingScreenState();
}

class _DailyTrainingScreenState extends State<DailyTrainingScreen> {
  final _results = <GameResult>[];
  final _paused = ValueNotifier(false);
  final _clock = Stopwatch();
  late final AppLifecycleListener _lifecycle;
  // Null mientras se muestran las instrucciones del siguiente juego.
  GameEngine? _engine;
  bool _hidden = false;
  bool _confirming = false;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _hidden = state != AppLifecycleState.resumed;
        _updatePause();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _paused.dispose();
    super.dispose();
  }

  // En segundo plano o preguntando si salir, no corre ningún tiempo.
  void _updatePause() {
    _paused.value = _hidden || _confirming;
    if (_engine == null) return;
    _paused.value ? _clock.stop() : _clock.start();
  }

  Future<void> _start() async {
    final room = widget.room;
    if (room != null) {
      if (_starting) return;
      _starting = true;
      final ok = await room.start();
      _starting = false;
      if (!mounted) return;
      if (!ok) {
        return showMessage(
          context,
          'No se pudo empezar. Revisa tu conexión o si ya jugaste.',
        );
      }
    }
    final type = widget.games[_results.length];
    final day = widget.day;
    final random = Random(
      room?.seed ?? (day == null ? null : dailySeed(day) + type.index),
    );
    setState(() {
      _engine = switch (type) {
        MiniGameType.math => MathEngine(random),
        MiniGameType.memory => MemoryEngine(random),
        MiniGameType.attention => AttentionEngine(random),
      }..canRevive = room == null;
    });
    _clock
      ..reset()
      ..start();
  }

  void _finishGame() {
    final stats = widget.services.stats;
    final result = _engine!.result(_clock.elapsed);
    stats.save(stats.value.addResult(result));
    _results.add(result);
    if (widget.room case final room?) {
      room.submit(calculateBrainScore(result));
      // Vuelve a la sala, que muestra la clasificación.
      final route = ModalRoute.of(context)!;
      Navigator.of(context)
        ..popUntil((r) => r == route)
        ..pop();
      return;
    }
    if (_results.length < widget.games.length) {
      setState(() => _engine = null);
      return;
    }
    var reward = 0;
    if (widget.day case final day?) {
      final before = stats.value.coins;
      stats.save(stats.value.completeDaily(day));
      reward = stats.value.coins - before;
    }
    // Quita también un posible diálogo de salida abierto.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => ResultsScreen(
          services: widget.services,
          results: _results,
          day: widget.day,
          reward: reward,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  Future<void> _confirmExit() async {
    if (_confirming) return;
    _confirming = true;
    _updatePause();
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => LiquidGlassDialog(
        title: const Text('¿Salir?'),
        content: Text(
          widget.room == null
              ? 'Perderás la partida en curso.'
              : 'Perderás tu intento en esta sala.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Seguir jugando'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    _confirming = false;
    if (!mounted) return;
    leave == true ? Navigator.of(context).pop() : _updatePause();
  }

  Widget _intro(MiniGameType type) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        child: LiquidGlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(type.icon, size: 64, color: type.color),
              const SizedBox(height: 12),
              Text(
                type.title,
                textAlign: TextAlign.center,
                style: text.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(type.howTo, textAlign: TextAlign.center),
              if (widget.room != null)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Tienes un solo intento: si sales, lo pierdes.',
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 24),
              LiquidGlassButton(
                grande: true,
                label: 'Empezar',
                icon: Icons.play_arrow_rounded,
                onPressed: _start,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _game(GameEngine engine) {
    final key = ValueKey(_results.length);
    return switch (engine) {
      MathEngine() => MathGame(
        key: key,
        engine: engine,
        services: widget.services,
        paused: _paused,
        onOver: _finishGame,
      ),
      MemoryEngine() => MemoryGame(
        key: key,
        engine: engine,
        services: widget.services,
        paused: _paused,
        onOver: _finishGame,
      ),
      AttentionEngine() => AttentionGame(
        key: key,
        engine: engine,
        services: widget.services,
        paused: _paused,
        onOver: _finishGame,
      ),
      _ => throw StateError('Juego sin pantalla'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.games.length;
    final index = min(_results.length, total - 1);
    final type = widget.games[index];
    final engine = _engine;
    return PopScope(
      // Antes de empezar no hay nada que perder.
      canPop: engine == null && _results.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Pantalla(
        appBar: LiquidGlassAppBar(
          title: Text(
            widget.day == null
                ? type.skill
                : 'Entrenamiento ${index + 1}/$total',
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Column(
            children: [
              if (widget.day != null) ...[
                LinearProgressIndicator(
                  value: (index + 1) / total,
                  semanticsLabel: 'Juego ${index + 1} de $total',
                ),
                const SizedBox(height: 12),
              ],
              Expanded(child: engine == null ? _intro(type) : _game(engine)),
            ],
          ),
        ),
      ),
    );
  }
}
