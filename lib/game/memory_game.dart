import 'dart:math';

import 'package:flutter/material.dart';

import '../core/services.dart';
import '../logic/memory_engine.dart';
import '../widgets/revive_dialog.dart';
import '../widgets/score_badge.dart';

const _tiles = [
  ('roja', Color(0xFFEF4444)),
  ('azul', Color(0xFF2563EB)),
  ('verde', Color(0xFF16A34A)),
  ('amarilla', Color(0xFFFACC15)),
  ('morada', Color(0xFF9333EA)),
  ('naranja', Color(0xFFF97316)),
  ('cian', Color(0xFF06B6D4)),
  ('rosa', Color(0xFFEC4899)),
  ('café', Color(0xFF92400E)),
];

enum _Phase { showing, input, feedback }

class MemoryGame extends StatefulWidget {
  const MemoryGame({
    super.key,
    required this.engine,
    required this.services,
    required this.paused,
    required this.onOver,
  });

  final MemoryEngine engine;
  final AppServices services;
  final ValueNotifier<bool> paused;
  final VoidCallback onOver;

  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  final _sinceLast = Stopwatch()..start();
  late List<int> _sequence;
  // Se fija al mostrar la ronda, para que no crezca durante el "¡Bien!".
  int _cells = 4;
  _Phase _phase = _Phase.showing;
  String _message = '';
  int? _lit;
  // Al cambiar, la reproducción en curso se abandona.
  int _run = 0;

  @override
  void initState() {
    super.initState();
    widget.paused.addListener(_onPause);
    _sequence = widget.engine.generate();
    _show();
  }

  @override
  void dispose() {
    widget.paused.removeListener(_onPause);
    super.dispose();
  }

  void _onPause() {
    if (_phase != _Phase.showing) return;
    widget.paused.value ? _run++ : _show();
  }

  Future<void> _show() async {
    final run = ++_run;
    Future<bool> wait(int ms) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      return mounted && run == _run;
    }

    setState(() {
      _phase = _Phase.showing;
      _message = 'Observa';
      _lit = null;
      _cells = widget.engine.cells;
    });
    if (widget.paused.value || !await wait(700)) return;
    for (final cell in _sequence) {
      setState(() => _lit = cell);
      if (!await wait(450)) return;
      setState(() => _lit = null);
      if (!await wait(200)) return;
    }
    setState(() {
      _phase = _Phase.input;
      _message = 'Tu turno';
    });
  }

  Future<void> _tap(int cell) async {
    if (_phase != _Phase.input || widget.paused.value) return;
    final tap = widget.engine.validate(cell, _sinceLast.elapsed);
    _sinceLast.reset();
    widget.services.settings.buzz(tap != MemoryTap.wrong);
    setState(() => _lit = cell);
    if (tap == MemoryTap.good) {
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (mounted && _lit == cell) setState(() => _lit = null);
      return;
    }
    setState(() {
      _phase = _Phase.feedback;
      _message = tap == MemoryTap.roundDone ? '¡Bien!' : 'Fallaste';
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await offerRevive(context, widget.engine, widget.services.ads);
    if (!mounted) return;
    if (widget.engine.isOver) return widget.onOver();
    _sequence = widget.engine.generate();
    _show();
  }

  Widget _tile(int i) {
    final (name, color) = _tiles[i];
    final lit = _lit == i;
    return Semantics(
      label: 'Casilla $name',
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('cell-$i'),
          onTap: () => _tap(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            decoration: BoxDecoration(
              color: color.withValues(alpha: lit ? 1 : 0.35),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: lit ? Colors.white : color,
                width: lit ? 5 : 2,
              ),
              boxShadow: [if (lit) BoxShadow(color: color, blurRadius: 24)],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GameHeader(widget.engine),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(_message, style: Theme.of(context).textTheme.titleLarge),
        ),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.count(
                crossAxisCount: sqrt(_cells).toInt(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                padding: const EdgeInsets.all(12),
                physics: const NeverScrollableScrollPhysics(),
                children: [for (var i = 0; i < _cells; i++) _tile(i)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
