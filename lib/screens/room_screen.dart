import 'dart:math';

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

  static const _rowHeight = 60.0;

  Widget _player(int i, RoomPlayer player) {
    final mine = player.uid == widget.rooms.uid;
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: _rowHeight,
      child: LiquidGlassCard(
        blur: 0,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        tintColor: mine ? widget.room.game.color : null,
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
                mine ? '${player.name} (tú)' : player.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
    );
  }

  Widget _ranking(List<RoomPlayer> players) => LayoutBuilder(
    builder: (context, box) {
      var fit = max(1, box.maxHeight ~/ _rowHeight);
      // Una fila queda para decir cuántos no caben.
      if (players.length > fit) fit = max(1, fit - 1);
      final shown = visibleRows(
        players.length,
        players.indexWhere((p) => p.uid == widget.rooms.uid),
        fit,
      );
      final hidden = players.length - shown.length;
      return Column(
        children: [
          for (final i in shown) _player(i, players[i]),
          if (hidden > 0) Text('y $hidden más'),
        ],
      );
    },
  );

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
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                Expanded(
                  child: snapshot.hasError
                      ? const Text(
                          'No se pudo cargar la sala. Revisa tu conexión.',
                          textAlign: TextAlign.center,
                        )
                      : !snapshot.hasData
                      ? const Center(child: CircularProgressIndicator())
                      : _ranking(players),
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
            ),
          );
        },
      ),
    );
  }
}

/// Posiciones que se enseñan cuando solo caben [fit] de [total]: las primeras,
/// cambiando la última por la propia ([mine]) si quedaba fuera.
List<int> visibleRows(int total, int mine, int fit) {
  final rows = [for (var i = 0; i < min(total, fit); i++) i];
  if (mine >= rows.length) rows.last = mine;
  return rows;
}
