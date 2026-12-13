import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/score_calculator.dart';
import '../core/services.dart';
import '../data/models/game_result.dart';
import '../widgets/ajuste.dart';
import '../widgets/liquid_glass/liquid_glass_appbar.dart';
import '../widgets/liquid_glass/liquid_glass_button.dart';
import '../widgets/liquid_glass/liquid_glass_card.dart';
import '../widgets/pantalla.dart';
import 'daily_training_screen.dart';
import 'stats_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.services,
    required this.results,
    required this.day,
    required this.reward,
  });

  final AppServices services;
  final List<GameResult> results;
  final DateTime? day;
  // Monedas ganadas ahora; 0 en práctica o si ya se había entrenado hoy.
  final int reward;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _offerUsed = false;
  bool _doubled = false;

  @override
  void dispose() {
    widget.services.ads.sessionFinished();
    super.dispose();
  }

  Future<void> _double() async {
    setState(() => _offerUsed = true);
    if (!await widget.services.ads.showRewarded()) return;
    final stats = widget.services.stats;
    stats.save(stats.value.addCoins(widget.reward));
    if (mounted) setState(() => _doubled = true);
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.results;
    final text = Theme.of(context).textTheme;
    final points = results.fold(0, (sum, r) => sum + calculateBrainScore(r));
    final correct = results.fold(0, (sum, r) => sum + r.correct);
    final attempts = results.fold(correct, (sum, r) => sum + r.mistakes);
    final accuracy = attempts == 0 ? 0 : (100 * correct / attempts).round();
    final time = results.fold(Duration.zero, (sum, r) => sum + r.duration);
    final seconds = (time.inSeconds % 60).toString().padLeft(2, '0');
    final profile = widget.services.stats.value;

    return Pantalla(
      appBar: const LiquidGlassAppBar(title: Text('Resultados')),
      child: Ajustado(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LiquidGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Puntuación', style: text.titleMedium),
                  Text('$points', style: text.displaySmall),
                  Text(
                    'Precisión $accuracy % · Tiempo ${time.inMinutes}:$seconds',
                  ),
                  if (results.length > 1) ...[
                    const Divider(height: 24),
                    for (final r in results)
                      Row(
                        children: [
                          Icon(r.type.icon, color: r.type.color, size: 20),
                          const SizedBox(width: 8),
                          Expanded(child: Text(r.type.skill)),
                          Text('${calculateBrainScore(r)}'),
                        ],
                      ),
                  ],
                ],
              ),
            ),
            if (widget.reward > 0) ...[
              const SizedBox(height: 12),
              LiquidGlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '+${widget.reward * (_doubled ? 2 : 1)} monedas · '
                      'Racha de ${profile.streakDays} '
                      '${profile.streakDays == 1 ? 'día' : 'días'}',
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                    if (!_offerUsed && widget.services.ads.hasRewarded) ...[
                      const SizedBox(height: 12),
                      LiquidGlassButton(
                        variant: LiquidGlassButtonVariant.secondary,
                        icon: Icons.ondemand_video_rounded,
                        label: 'Duplicar con un anuncio',
                        onPressed: _double,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            LiquidGlassButton(
              grande: true,
              icon: Icons.replay_rounded,
              label: 'Repetir',
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => DailyTrainingScreen(
                    services: widget.services,
                    games: [for (final r in results) r.type],
                    day: widget.day,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.share_rounded),
              label: const Text('Compartir'),
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  text:
                      'Conseguí $points puntos en Mente Activa 🧠 con '
                      '$accuracy % de precisión.',
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.bar_chart_rounded),
              label: const Text('Ver estadísticas'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StatsScreen(services: widget.services),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Volver al inicio'),
            ),
          ],
        ),
      ),
    );
  }
}
