// Cuenta, sincronización, reglas y salas contra los emuladores de Firebase:
// firebase emulators:exec --project mente-activa-19652 --only auth,firestore
//   "flutter test integration_test -d <emulador de Android>"
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mente_activa/data/models/game_result.dart';
import 'package:mente_activa/data/models/mini_game.dart';
import 'package:mente_activa/data/repositories/cloud_repository.dart';
import 'package:mente_activa/data/repositories/rooms_repository.dart';
import 'package:mente_activa/data/repositories/stats_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _minute = 0;
GameResult game() => GameResult(
  type: MiniGameType.math,
  score: 50,
  correct: 2,
  mistakes: 0,
  duration: const Duration(seconds: 40),
  playedAt: DateTime(2026, 3, 1, 0, _minute++),
  levelReached: 1,
);

final denied = throwsA(
  isA<FirebaseException>().having((e) => e.code, 'code', 'permission-denied'),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('progreso, reglas, salas y borrado de cuenta', (tester) async {
    await Firebase.initializeApp();
    // 10.0.2.2 es el PC visto desde el emulador de Android.
    await FirebaseAuth.instance.useAuthEmulator('10.0.2.2', 9099);
    final db = FirebaseFirestore.instance
      ..useFirestoreEmulator('10.0.2.2', 8080);
    await FirebaseAuth.instance.signOut();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final stats = StatsRepository(prefs);

    var who = 'Ana';
    final cloud = CloudRepository(
      prefs,
      stats,
      credential: () async => GoogleAuthProvider.credential(
        idToken:
            '{"sub":"$who","email":"$who@example.com",'
            '"email_verified":true,"name":"$who Prueba"}',
      ),
    );
    Future<int> savedScore(String uid) async =>
        ((await cloud.userDoc(uid).get()).data()!['profile']
                as Map)['totalScore']
            as int;
    void play() => stats.save(stats.value.addResult(game()));

    // Lo jugado como invitado sube al entrar.
    play();
    expect(await cloud.signIn(), isTrue);
    expect(cloud.synced, isTrue);
    final ana = cloud.user!.uid;
    expect(await savedScore(ana), 55);

    // Cada partida nueva se sube sola.
    play();
    await db.waitForPendingWrites();
    expect(await savedScore(ana), 110);

    // Al salir el teléfono queda a cero; al volver se recupera y se une.
    expect(await cloud.signOut(), isTrue);
    expect(stats.value.totalScore, 0);
    play();
    await cloud.signIn();
    expect(stats.value.totalScore, 165);
    expect(await savedScore(ana), 165);

    // Salas.
    final rooms = RoomsRepository(cloud);
    final room = await rooms.create(MiniGameType.memory);
    expect(await rooms.start(room.code), isTrue);
    expect(await rooms.start(room.code), isFalse);
    rooms.submit(room.code, 500);
    await db.waitForPendingWrites();
    await expectLater(
      db.doc('rooms/${room.code}/players/$ana').update({'score': 900}),
      denied,
    );
    await expectLater(db.doc('rooms/${room.code}').update({'seed': 1}), denied);
    await expectLater(db.collection('rooms').get(), denied);
    expect(await rooms.join('ZZZZZZ'), isNull);

    // Otra cuenta: ni ve ni hereda el progreso de la primera.
    await cloud.signOut();
    who = 'Beto';
    await cloud.signIn();
    final beto = cloud.user!.uid;
    expect(stats.value.totalScore, 0);
    await expectLater(cloud.userDoc(ana).get(), denied);
    await expectLater(cloud.userDoc(ana).set({'profile': 1}), denied);
    expect((await rooms.join(room.code))!.seed, room.seed);
    await expectLater(
      db.doc('rooms/${room.code}/players/$ana').update({'score': 1}),
      denied,
    );
    final players = await rooms.players(room.code).first;
    expect(players.map((p) => (p.name, p.score)), [
      ('Ana', 500),
      ('Beto', null),
    ]);
    // No se puede anotar puntuación sin haber gastado el intento.
    await expectLater(
      db.doc('rooms/${room.code}/players/$beto').update({'score': 999}),
      denied,
    );

    // Borrar la cuenta se lleva progreso, jugador de la sala y sesión.
    play();
    await db.waitForPendingWrites();
    expect(await cloud.deleteAccount(), isTrue);
    expect(cloud.user, isNull);
    expect(stats.value.totalScore, 0);
    who = 'Ana';
    await cloud.signIn();
    expect((await rooms.players(room.code).first).map((p) => p.name), ['Ana']);
    who = 'Beto';
    await cloud.signOut();
    await cloud.signIn();
    expect(stats.value.totalScore, 0);
  });
}
