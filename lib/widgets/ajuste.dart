import 'dart:math';

import 'package:flutter/material.dart';

/// Dibuja toda la app sobre un lienzo de al menos [diseno] y lo escala a la
/// pantalla: en un teléfono pequeño encoge y en una tableta crece.
class Lienzo extends StatelessWidget {
  const Lienzo({super.key, required this.child});

  static const diseno = Size(400, 800);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Android puede dar tamaño cero en el primer cuadro.
    if (media.size.isEmpty) return child;
    final scale = min(
      media.size.width / diseno.width,
      media.size.height / diseno.height,
    );
    final size = media.size / scale;
    return FittedBox(
      child: SizedBox.fromSize(
        size: size,
        child: MediaQuery(
          data: media.copyWith(
            size: size,
            devicePixelRatio: media.devicePixelRatio * scale,
            padding: media.padding / scale,
            viewPadding: media.viewPadding / scale,
            viewInsets: media.viewInsets / scale,
            // Sin scroll, una letra mayor dejaría botones fuera.
            textScaler: media.textScaler.clamp(maxScaleFactor: 1.3),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Nunca hace scroll: si el contenido no cabe, se encoge entero.
class Ajustado extends StatelessWidget {
  const Ajustado({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: SizedBox(
          width: box.maxWidth,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: child,
          ),
        ),
      ),
    ),
  );
}
