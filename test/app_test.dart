import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mente_activa/core/services.dart';
import 'package:mente_activa/game/attention_game.dart';
import 'package:mente_activa/game/math_game.dart';
import 'package:mente_activa/main.dart';
import 'package:mente_activa/screens/results_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('el entrenamiento diario completo llega a resultados', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final services = AppServices(await SharedPreferences.getInstance());
    await tester.pumpWidget(MenteActivaApp(services: services));

    Future<void> wait(int seconds) async {
      for (var i = 0; i < seconds * 4; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    await tester.tap(find.text('Entrenamiento diario'));
    await wait(1);
    // Juega mal a propósito hasta que se acaben los tres juegos.
    for (var i = 0; i < 100; i++) {
      if (find.byType(ResultsScreen).evaluate().isNotEmpty) break;
      if (find.text('Empezar').evaluate().isNotEmpty) {
        await tester.tap(find.text('Empezar'));
      } else if (find.byType(MathGame).evaluate().isNotEmpty) {
        await wait(5);
      } else if (find.byType(AttentionGame).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('tile-0')));
      } else {
        // Memoria: deja ver la secuencia; la partida puede acabar mientras.
        await wait(5);
        final cell = find.byKey(const ValueKey('cell-0'));
        if (cell.evaluate().isNotEmpty) await tester.tap(cell);
      }
      await wait(1);
      expect(tester.takeException(), isNull);
    }
    await wait(1);

    expect(find.text('Volver al inicio'), findsOneWidget);
    expect(services.stats.value.history, hasLength(3));
    expect(services.stats.value.streakDays, 1);
    expect(services.stats.value.coins, 10);

    await tester.tap(find.text('Volver al inicio'));
    await wait(1);
    expect(find.text('Repetir entrenamiento'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
