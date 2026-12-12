import 'package:flutter/material.dart';

import '../logic/game_engine.dart';
import 'liquid_glass/liquid_glass_card.dart';

/// Píldora con un icono y un número; [label] es lo que lee el lector de
/// pantalla.
class ScoreBadge extends StatelessWidget {
  const ScoreBadge({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: LiquidGlassCard(
      blur: 0,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 6),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    ),
  );
}

/// Puntos, nivel y vidas (o lo que se pase en [last]) de la partida.
class GameHeader extends StatelessWidget {
  const GameHeader(this.engine, {super.key, this.last});

  final GameEngine engine;
  final Widget? last;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      ScoreBadge(
        icon: Icons.star_rounded,
        color: Colors.amber,
        label: 'Puntos',
        value: '${engine.getScore()}',
      ),
      ScoreBadge(
        icon: Icons.trending_up_rounded,
        label: 'Nivel',
        value: '${engine.level}',
      ),
      last ??
          ScoreBadge(
            icon: Icons.favorite_rounded,
            color: Colors.red,
            label: 'Vidas',
            value: '${engine.lives}',
          ),
    ],
  );
}
