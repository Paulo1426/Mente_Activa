import 'package:flutter/material.dart';

/// Barra que se vacía a medida que [animation] avanza.
class TimerBar extends StatelessWidget {
  const TimerBar(this.animation, {super.key});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) => LinearProgressIndicator(
      value: 1 - animation.value,
      minHeight: 10,
      borderRadius: BorderRadius.circular(5),
      semanticsLabel: 'Tiempo restante',
    ),
  );
}
