import 'package:flutter/material.dart';

import '../core/score_calculator.dart';
import '../core/services.dart';
import '../data/models/mini_game.dart';
import '../widgets/ajuste.dart';
import '../widgets/account_button.dart';
import '../widgets/liquid_glass/liquid_glass_button.dart';
import '../widgets/liquid_glass/liquid_glass_dialog.dart';
import '../widgets/mini_game_card.dart';
import '../widgets/pantalla.dart';
import '../widgets/score_badge.dart';
import 'daily_training_screen.dart';
import 'rooms_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Al volver a la app puede haber cambiado el día.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        setState(() {});
        // Trae lo que se haya jugado en otro teléfono.
        widget.services.cloud?.sync();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _open(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _rooms() async {
    final cloud = widget.services.cloud!;
    if (cloud.user == null && !await signInWithFeedback(context, cloud)) return;
    if (mounted) _open(RoomsScreen(services: widget.services));
  }

  void _settings() {
    final settings = widget.services.settings;
    showDialog<void>(
      context: context,
      builder: (context) => ListenableBuilder(
        listenable: settings,
        builder: (context, _) => LiquidGlassDialog(
          title: const Text('Ajustes'),
          content: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Vibración'),
                  value: settings.haptics,
                  onChanged: (value) => settings.haptics = value,
                ),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                    ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Oscuro')),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (value) =>
                      settings.themeMode = value.single,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    final text = Theme.of(context).textTheme;
    return Pantalla(
      child: ValueListenableBuilder(
        valueListenable: services.stats,
        builder: (context, profile, _) {
          final today = DateTime.now();
          final done = profile.trainedOn(today);
          return Ajustado(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (services.cloud case final cloud?) AccountButton(cloud),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Ajustes',
                      icon: const Icon(Icons.settings_rounded),
                      onPressed: _settings,
                    ),
                  ],
                ),
                Center(
                  child: Image.asset(
                    'assets/images/logo.webp',
                    width: 112,
                    semanticLabel: 'Logo de Mente Activa',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mente Activa',
                  textAlign: TextAlign.center,
                  style: text.headlineLarge,
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ScoreBadge(
                      icon: Icons.local_fire_department_rounded,
                      color: Colors.deepOrange,
                      label: 'Racha en días',
                      value: '${profile.streakOn(today)}',
                    ),
                    ScoreBadge(
                      icon: Icons.star_rounded,
                      color: Colors.amber,
                      label: 'Puntuación total',
                      value: '${profile.totalScore}',
                    ),
                    ScoreBadge(
                      icon: Icons.paid_rounded,
                      color: Colors.amber.shade800,
                      label: 'Monedas',
                      value: '${profile.coins}',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                LiquidGlassButton(
                  grande: true,
                  icon: done ? Icons.replay_rounded : Icons.play_arrow_rounded,
                  label: done
                      ? 'Repetir entrenamiento'
                      : 'Entrenamiento diario',
                  onPressed: () {
                    final day = DateTime.now();
                    _open(
                      DailyTrainingScreen(
                        services: services,
                        games: getDailyGames(day),
                        day: day,
                      ),
                    );
                  },
                ),
                if (done)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      '¡Completado hoy! Vuelve mañana para seguir la racha.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (services.cloud != null) ...[
                  const SizedBox(height: 12),
                  LiquidGlassButton(
                    variant: LiquidGlassButtonVariant.secondary,
                    icon: Icons.groups_rounded,
                    label: 'Competir en salas',
                    onPressed: _rooms,
                  ),
                ],
                const SizedBox(height: 20),
                Text('Juegos de hoy', style: text.titleMedium),
                const SizedBox(height: 8),
                for (final MiniGameType type in getDailyGames(today))
                  MiniGameCard(
                    type: type,
                    best: profile.bestScores[type] ?? 0,
                    onTap: () => _open(
                      DailyTrainingScreen(services: services, games: [type]),
                    ),
                  ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.bar_chart_rounded),
                  label: const Text('Estadísticas'),
                  onPressed: () => _open(StatsScreen(services: services)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
