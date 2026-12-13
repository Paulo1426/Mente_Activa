import 'package:flutter/material.dart';

import '../core/services.dart';
import '../data/models/mini_game.dart';
import '../data/repositories/rooms_repository.dart';
import '../widgets/account_button.dart';
import '../widgets/ajuste.dart';
import '../widgets/liquid_glass/liquid_glass_appbar.dart';
import '../widgets/liquid_glass/liquid_glass_button.dart';
import '../widgets/liquid_glass/liquid_glass_card.dart';
import '../widgets/pantalla.dart';
import 'room_screen.dart';

/// Crear una sala, entrar con un código o volver a una anterior.
class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  late final _rooms = RoomsRepository(widget.services.cloud!);
  late final _mine = _rooms.mine();
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _open(Future<Room?> Function() request) async {
    if (_busy) return;
    setState(() => _busy = true);
    Room? room;
    String? problem;
    try {
      room = await request();
      if (room == null) problem = 'No existe una sala con ese código.';
    } catch (error) {
      debugPrint('Fallo en la sala: $error');
      problem = 'No se pudo abrir la sala. Revisa tu conexión.';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (problem != null) return showMessage(context, problem);
    _code.clear();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RoomScreen(services: widget.services, rooms: _rooms, room: room!),
      ),
    );
  }

  void _join(String text) {
    final code = text.trim().toUpperCase();
    if (code.length != RoomsRepository.codeLength) {
      return showMessage(
        context,
        'El código tiene ${RoomsRepository.codeLength} caracteres.',
      );
    }
    _open(() => _rooms.join(code));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Pantalla(
      appBar: const LiquidGlassAppBar(title: Text('Salas')),
      resizeToAvoidBottomInset: false,
      child: Ajustado(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_busy) const LinearProgressIndicator(),
            LiquidGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Entrar con un código', style: text.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _code,
                    maxLength: RoomsRepository.codeLength,
                    textCapitalization: TextCapitalization.characters,
                    autocorrect: false,
                    decoration: const InputDecoration(labelText: 'Código'),
                    onSubmitted: _join,
                  ),
                  FilledButton(
                    onPressed: () => _join(_code.text),
                    child: const Text('Entrar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LiquidGlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Crear una sala', style: text.titleMedium),
                  const SizedBox(height: 4),
                  const Text('Elige el juego en el que van a competir.'),
                  for (final game in MiniGameType.values) ...[
                    const SizedBox(height: 12),
                    LiquidGlassButton(
                      icon: game.icon,
                      label: game.title,
                      color: game.color,
                      onPressed: () => _open(() => _rooms.create(game)),
                    ),
                  ],
                ],
              ),
            ),
            StreamBuilder(
              stream: _mine,
              builder: (context, snapshot) {
                final codes = snapshot.data ?? const <String>[];
                if (codes.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tus salas', style: text.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final code in codes.take(8))
                            ActionChip(
                              label: Text(code),
                              onPressed: () => _join(code),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
