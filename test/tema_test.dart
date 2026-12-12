import 'package:mente_activa/theme/liquid_glass_theme.dart';
import 'package:mente_activa/widgets/liquid_glass/liquid_background.dart';
import 'package:mente_activa/widgets/liquid_glass/liquid_glass_appbar.dart';
import 'package:mente_activa/widgets/liquid_glass/liquid_glass_bottom_nav.dart';
import 'package:mente_activa/widgets/liquid_glass/liquid_glass_button.dart';
import 'package:mente_activa/widgets/liquid_glass/liquid_glass_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('el tema liquid glass se pinta en claro y oscuro', (
    tester,
  ) async {
    // Sin red: las fuentes deben salir de lib/assets/fonts.
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final oscuro in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLiquidGlassTheme(oscuro: oscuro),
          home: LiquidBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: const LiquidGlassAppBar(title: Text('Título')),
              body: Column(
                children: [
                  LiquidGlassButton(onPressed: () {}, label: 'Jugar'),
                  const LiquidGlassDialog(title: Text('Aviso')),
                ],
              ),
              bottomNavigationBar: LiquidGlassBottomNav(
                items: const [
                  (icon: Icons.home, label: 'Inicio'),
                  (icon: Icons.bar_chart, label: 'Progreso'),
                ],
                currentIndex: 0,
                onTap: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    }
  });
}
