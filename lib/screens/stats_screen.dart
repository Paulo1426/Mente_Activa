import 'dart:math';

import 'package:flutter/material.dart';

import '../core/services.dart';
import '../data/models/mini_game.dart';
import '../widgets/ajuste.dart';
import '../widgets/liquid_glass/liquid_glass_appbar.dart';
import '../widgets/liquid_glass/liquid_glass_card.dart';
import '../widgets/pantalla.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final profile = services.stats.value;
    final text = Theme.of(context).textTheme;
    final highest = profile.bestScores.values.fold(1, max);

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: text.titleMedium),
        ],
      ),
    );

    Widget bar(MiniGameType type) {
      final best = profile.bestScores[type] ?? 0;
      return Expanded(
        child: Semantics(
          label: '${type.skill}: mejor puntuación $best',
          excludeSemantics: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('$best', style: text.titleMedium),
              const SizedBox(height: 4),
              Container(
                width: 48,
                height: 4 + 140 * best / highest,
                decoration: BoxDecoration(
                  color: type.color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 6),
              Text(type.skill, style: text.labelMedium),
            ],
          ),
        ),
      );
    }

    return Pantalla(
      appBar: const LiquidGlassAppBar(title: Text('Estadísticas')),
      child: Ajustado(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LiquidGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Mejor puntuación por juego', style: text.titleMedium),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [for (final t in MiniGameType.values) bar(t)],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LiquidGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  row('Racha actual', '${profile.streakOn(DateTime.now())}'),
                  row('Mejor racha', '${profile.bestStreak}'),
                  row('Puntuación total', '${profile.totalScore}'),
                  row('Monedas', '${profile.coins}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
