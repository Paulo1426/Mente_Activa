import 'package:flutter/material.dart';

import '../core/ads.dart';
import '../logic/game_engine.dart';
import 'liquid_glass/liquid_glass_dialog.dart';

/// Sin vidas: ofrece seguir a cambio de un anuncio, una vez por partida y solo
/// si hay uno cargado.
Future<void> offerRevive(
  BuildContext context,
  GameEngine engine,
  Ads ads,
) async {
  if (!ads.hasRewarded || !engine.takeReviveOffer()) return;
  final accepted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => LiquidGlassDialog(
      icon: const Icon(Icons.favorite_rounded, size: 40),
      title: const Text('Sin vidas'),
      content: const Text('Mira un anuncio y sigue jugando con 1 vida.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Terminar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Ver anuncio'),
        ),
      ],
    ),
  );
  if (accepted == true && await ads.showRewarded()) engine.revive();
}
