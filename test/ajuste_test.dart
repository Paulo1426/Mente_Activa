import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mente_activa/core/services.dart';
import 'package:mente_activa/data/models/game_result.dart';
import 'package:mente_activa/data/models/mini_game.dart';
import 'package:mente_activa/data/repositories/rooms_repository.dart';
import 'package:mente_activa/main.dart';
import 'package:mente_activa/screens/results_screen.dart';
import 'package:mente_activa/screens/room_screen.dart';
import 'package:mente_activa/widgets/ajuste.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Rooms extends Fake implements RoomsRepository {
  @override
  String get uid => 'p25';

  @override
  Stream<List<RoomPlayer>> players(String code) => Stream.value([
    for (var i = 0; i < 30; i++)
      (
        uid: 'p$i',
        name: i == 25 ? 'Paula' : 'Jugador con un nombre bastante largo',
        started: i == 25 ? false : true,
        score: i == 25 ? null : 9000 - i,
      ),
  ]);
}

void main() {
  const sizes = [
    Size(320, 480),
    Size(360, 640),
    Size(412, 915),
    Size(800, 1280),
    Size(1280, 800),
  ];

  test('en la clasificación siempre sale tu fila', () {
    expect(visibleRows(3, 1, 5), [0, 1, 2]);
    expect(visibleRows(30, 2, 4), [0, 1, 2, 3]);
    expect(visibleRows(30, 25, 4), [0, 1, 2, 25]);
    expect(visibleRows(30, -1, 4), [0, 1, 2, 3]);
  });

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('cabe sin scroll en $size con letra x$scale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({});
        final services = AppServices(await SharedPreferences.getInstance());

        Future<void> settle() async {
          for (var i = 0; i < 8; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        void fits(Finder finder) {
          expect(tester.takeException(), isNull);
          for (final s in tester.stateList<ScrollableState>(
            find.byType(Scrollable),
          )) {
            expect(s.position.maxScrollExtent, 0);
          }
          final rect = tester.getRect(finder);
          expect(rect.top, greaterThanOrEqualTo(-0.5));
          expect(rect.left, greaterThanOrEqualTo(-0.5));
          expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
          expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
        }

        Future<void> app(Widget home) async {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => Lienzo(child: child!),
              home: home,
            ),
          );
          await settle();
        }

        await tester.pumpWidget(MenteActivaApp(services: services));
        await settle();
        fits(find.byTooltip('Ajustes'));
        fits(find.text('Estadísticas'));

        await tester.tap(find.text('Estadísticas'));
        await settle();
        fits(find.text('Monedas'));

        for (final type in MiniGameType.values) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(MenteActivaApp(services: services));
          await settle();
          await tester.tap(find.text(type.title));
          await settle();
          fits(find.text('Empezar'));
          await tester.tap(find.text('Empezar'));
          await settle();
          fits(find.byIcon(Icons.trending_up_rounded));
        }

        final results = [
          for (final type in MiniGameType.values)
            GameResult(
              type: type,
              score: 50,
              correct: 2,
              mistakes: 1,
              duration: const Duration(seconds: 40),
              playedAt: DateTime(2026, 3, 1),
              levelReached: 1,
            ),
        ];
        await app(
          ResultsScreen(
            services: services,
            results: results,
            day: DateTime(2026, 3, 1),
            reward: 10,
          ),
        );
        fits(find.text('Volver al inicio'));

        await app(
          RoomScreen(
            services: services,
            rooms: _Rooms(),
            room: (code: 'ABCDEF', game: MiniGameType.math, seed: 1),
          ),
        );
        fits(find.text('Paula (tú)'));
        fits(find.textContaining('más'));
        fits(find.text('Jugar mi intento'));

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
      });
    }
  }
}
