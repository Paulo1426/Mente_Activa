import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/services.dart';
import '../data/repositories/rooms_repository.dart';
import '../widgets/liquid_glass/liquid_glass_appbar.dart';
import '../widgets/liquid_glass/liquid_glass_button.dart';
import '../widgets/liquid_glass/liquid_glass_card.dart';
import '../widgets/pantalla.dart';
import 'daily_training_screen.dart';

/// Código de la sala y clasificación en vivo.
class RoomScreen extends StatefulWidget {
  const RoomScreen({
    super.key,
    required this.services,
    required this.rooms,
    required this.room,
  });

  final AppServices services;
  final RoomsRepository rooms;
  final Room room;

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  late final _players = widget.rooms.players(widget.room.code);

  void _play() {
    final room = widget.room;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DailyTrainingScreen(
          services: widget.services,
          games: [room.game],
          room: (
            seed: room.seed,
            start: () => widget.rooms.start(room.code),
            submit: (score) => widget.rooms.submit(room.code, score),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final text = Theme.of(context).textTheme;
    return Pantalla(
      appBar: const LiquidGlassAppBar(title: Text('Sala')),
      child: StreamBuilder(
        stream: _players,
        builder: (context, snapshot) {
          final players = snapshot.data ?? const <RoomPlayer>[];
          final me = players
              .where((p) => p.uid == widget.rooms.uid)
              .firstOrNull;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              LiquidGlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(room.game.title, style: text.titleMedium),
                    SelectableText(
                      room.code,
                      style: text.titleLarge?.copyWith(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('Invitar'),
                      onPressed: () => SharePlus.instance.share(
                        ShareParams(
                          text:
                              'Compite conmigo en Mente Activa: entra en '
                              'Salas con el código ${room.code} '
                              '(${room.game.title}).',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (snapshot.hasError)
                const Text(
                  'No se pudo cargar la sala. Revisa tu conexión.',
                  textAlign: TextAlign.center,
                )
              else if (!snapshot.hasData)
                const Center(child: CircularProgressIndicator()),
              for (final (i, player) in players.indexed)
                LiquidGlassCard(
                  blur: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  tintColor: player.uid == me?.uid ? room.game.color : null,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 32,
                        child: Text(
                          player.score == null ? '–' : '${i + 1}',
                          style: text.titleMedium,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          player.uid == me?.uid
                              ? '${player.name} (tú)'
                              : player.name,
                        ),
                      ),
                      Text(
                        player.score?.toString() ??
                            (player.started ? 'Sin terminar' : 'Por jugar'),
                        style: text.titleMedium,
                      ),
                    ],
                  ),
                ),
              if (me != null && !me.started) ...[
                const SizedBox(height: 12),
                LiquidGlassButton(
                  grande: true,
                  icon: Icons.play_arrow_rounded,
                  label: 'Jugar mi intento',
                  onPressed: _play,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
