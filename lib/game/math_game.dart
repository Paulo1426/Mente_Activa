import 'package:flutter/material.dart';

import '../core/services.dart';
import '../logic/math_engine.dart';
import '../widgets/liquid_glass/liquid_glass_button.dart';
import '../widgets/revive_dialog.dart';
import '../widgets/score_badge.dart';
import '../widgets/timer_bar.dart';

class MathGame extends StatefulWidget {
  const MathGame({
    super.key,
    required this.engine,
    required this.services,
    required this.paused,
    required this.onOver,
  });

  final MathEngine engine;
  final AppServices services;
  final ValueNotifier<bool> paused;
  final VoidCallback onOver;

  @override
  State<MathGame> createState() => _MathGameState();
}

class _MathGameState extends State<MathGame>
    with SingleTickerProviderStateMixin {
  // preserve: con "quitar animaciones" el tiempo no debe acortarse.
  late final _timer = AnimationController(
    vsync: this,
    duration: MathEngine.timeLimit,
    animationBehavior: AnimationBehavior.preserve,
  );
  final _clock = Stopwatch();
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
    widget.engine.generate();
    _answered = false;
    _picked = null;
    _timer.reset();
    _clock.reset();
    _onPause();
    if (mounted) setState(() {});
  }

  // Detiene o reanuda el tiempo de la pregunta en curso.
  void _onPause() {
    if (_answered) return;
    if (widget.paused.value) {
      _timer.stop();
      _clock.stop();
    } else {
      _timer.forward();
      _clock.start();
    }
  }

  Future<void> _answer(int? option) async {
    if (_answered) return;
    _timer.stop();
    _clock.stop();
    final ok = widget.engine.validate(option, _clock.elapsed);
    widget.services.settings.buzz(ok);
    setState(() {
      _answered = true;
      _picked = option;
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    await offerRevive(context, widget.engine, widget.services.ads);
    if (!mounted) return;
    widget.engine.isOver ? widget.onOver() : _next();
  }

  Widget _option(int value) {
    final answer = widget.engine.question.answer;
    final color = !_answered
        ? null
        : value == answer
        ? Colors.green.shade700
        : value == _picked
        ? Colors.red.shade700
        : null;
    return Expanded(
      child: LiquidGlassButton(
        grande: true,
        tamanoTexto: 26,
        label: '$value',
        color: color,
        onPressed: () => _answer(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;
    final text = Theme.of(context).textTheme;
    final options = engine.question.options;
    return Column(
      children: [
        GameHeader(engine),
        const SizedBox(height: 16),
        TimerBar(_timer),
        const SizedBox(height: 8),
        Text('Combo ×${engine.combo}', style: text.labelLarge),
        Expanded(
          child: Center(
            child: FittedBox(
              child: Text(
                engine.question.text,
                // Manrope: la fuente pixel no trae bien los signos.
                style: text.titleLarge?.copyWith(
                  fontSize: 52,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        for (var row = 0; row < 2; row++) ...[
          Row(
            children: [
              _option(options[row * 2]),
              const SizedBox(width: 12),
              _option(options[row * 2 + 1]),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
