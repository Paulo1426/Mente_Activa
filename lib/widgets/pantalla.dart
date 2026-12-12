import 'package:flutter/material.dart';

import 'liquid_glass/liquid_background.dart';

/// Colores del logo, usados en las manchas del fondo.
abstract final class Marca {
  static const azul = Color(0xFF0A5BFF);
  static const cian = Color(0xFF00E0D5);
  static const amarillo = Color(0xFFFFD000);
}

/// Pantalla con el fondo líquido detrás de un Scaffold transparente.
class Pantalla extends StatelessWidget {
  const Pantalla({super.key, required this.child, this.appBar});

  final Widget child;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) => BackdropGroup(
    child: LiquidBackground(
      acento: Marca.azul,
      manchas: (Marca.cian, Marca.amarillo),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar,
        body: SafeArea(child: child),
      ),
    ),
  );
}
