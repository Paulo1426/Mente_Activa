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
  const Pantalla({
    super.key,
    required this.child,
    this.appBar,
    this.resizeToAvoidBottomInset,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) => BackdropGroup(
    child: LiquidBackground(
      acento: Marca.azul,
      manchas: (Marca.cian, Marca.amarillo),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        // En pantallas anchas el contenido no se estira.
        body: SafeArea(
          child: Center(
            child: SizedBox(width: 520, height: double.infinity, child: child),
          ),
        ),
      ),
    ),
  );
}
