import 'dart:math';

import 'package:flutter/material.dart';

import '../core/services.dart';
import '../logic/attention_engine.dart';
import '../theme.dart';
import '../widgets/score_badge.dart';
import '../widgets/timer_bar.dart';

class AttentionGame extends StatefulWidget {
  const AttentionGame({
    super.key,
    required this.engine,
    required this.services,
    required this.paused,
    required this.onOver,
  });

  final AttentionEngine engine;
  final AppServices services;
  final ValueNotifier<bool> paused;
  final VoidCallback onOver;

  @override
  State<AttentionGame> createState() => _AttentionGameState();
}

class _AttentionGameState extends State<AttentionGame>
    with SingleTickerProviderStateMixin {
  late final _timer = AnimationController(
    vsync: this,
    duration: AttentionEngine.timeLimit,
    animationBehavior: AnimationBehavior.preserve,
  );
  final _clock = Stopwatch();
  late List<Tile> _grid;
  bool _timed = false;
  bool _answered = false;
  int? _picked;

  @override
  void initState() {
    super.initState();
    _timer.addStatusListener((status) {
      if (status == AnimationStatus.completed) _answer(null);
    });
    widget.paused.addListener(_onPause);
    _next();
  }

  @override
  void dispose() {
    widget.paused.removeListener(_onPause);
    _timer.dispose();
    super.dispose();
  }

  void _next() {
    _timed = widget.engine.isTimed;
    _grid = widget.engine.generate();
    _answered = false;
    _picked = null;
    _timer.reset();
    _clock.reset();
    _onPause();
    if (mounted) setState(() {});
  }

  void _onPause() {
    if (_answered) return;
    if (widget.paused.value) {
      _timer.stop();
      _clock.stop();
    } else {
      if (_timed) _timer.forward();
      _clock.start();
    }
  }

  Future<void> _answer(int? index) async {
    if (_answered) return;
    _timer.stop();
    _clock.stop();
    final ok = widget.engine.validate(index, _clock.elapsed);
    widget.services.settings.buzz(ok);
    setState(() {
      _answered = true;
      _picked = index;
    });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    widget.engine.isOver ? widget.onOver() : _next();
  }

  Widget _tile(int i, int side) {
    final tile = _grid[i];
    final paleta = context.paleta;
    // Al responder se marca en verde la correcta y en rojo el error.
    final mark = !_answered
        ? null
        : i == widget.engine.oddIndex
        ? Colors.green
        : i == _picked
        ? Colors.red
        : null;
    return Semantics(
      label: 'Fila ${i ~/ side + 1}, columna ${i % side + 1}',
      button: true,
      child: Material(
        color: paleta.superficie.withValues(alpha: 0.75),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: mark ?? paleta.borde,
            width: mark == null ? 1 : 4,
          ),
        ),
        child: InkWell(
          key: ValueKey('tile-$i'),
          onTap: () => _answer(i),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: FittedBox(
              child: Transform.rotate(
                angle: tile.degrees * pi / 180,
                child: Icon(switch (tile.shape) {
                  TileShape.circle => Icons.circle,
                  TileShape.square => Icons.square,
                  TileShape.arrow => Icons.navigation,
                }, color: paleta.legible(Color(tile.color))),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;
    final side = sqrt(_grid.length).toInt();
    return Column(
      children: [
        GameHeader(
          engine,
          last: ScoreBadge(
            icon: Icons.grid_on_rounded,
            label: 'Cuadrícula',
            value:
                '${min(engine.correct + engine.mistakes + 1, AttentionEngine.totalGrids)}'
                '/${AttentionEngine.totalGrids}',
          ),
        ),
        const SizedBox(height: 16),
        // Ocupa su hueco aunque no haya límite, para que nada salte.
        Visibility.maintain(visible: _timed, child: TimerBar(_timer)),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.count(
                crossAxisCount: side,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < _grid.length; i++) _tile(i, side),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
