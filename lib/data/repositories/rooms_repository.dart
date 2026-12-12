import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/mini_game.dart';
import 'cloud_repository.dart';

typedef Room = ({String code, MiniGameType game, int seed});

typedef RoomPlayer = ({String uid, String name, bool started, int? score});

/// Salas: todos juegan el mismo juego con la misma semilla, cada uno cuando
/// quiera y con un solo intento. Requiere sesión iniciada.
class RoomsRepository {
  RoomsRepository(this._cloud);

  static const codeLength = 6;
  // Sin 0/O ni 1/I/L, que se confunden al dictar el código.
  static const _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  final CloudRepository _cloud;

  FirebaseFirestore get _db => _cloud.db;
  String get uid => _cloud.user!.uid;

  DocumentReference<Map<String, dynamic>> _room(String code) =>
      _db.collection('rooms').doc(code);

  DocumentReference<Map<String, dynamic>> _me(String code) =>
      _room(code).collection('players').doc(uid);

  static String newCode([Random? random]) {
    random ??= Random.secure();
    return [
      for (var i = 0; i < codeLength; i++)
        _alphabet[random.nextInt(_alphabet.length)],
    ].join();
  }

  Future<Room> create(MiniGameType game) async {
    var code = newCode();
    while ((await _get(_room(code))).exists) {
      code = newCode();
    }
    await _room(code)
        .set({
          'game': game.name,
          'seed': Random.secure().nextInt(1 << 31),
          'host': uid,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .timeout(CloudRepository.timeout);
    return (await join(code))!;
  }

  /// Entra en la sala; null si el código no existe.
  Future<Room?> join(String code) async {
    final data = (await _get(_room(code))).data();
    if (data == null) return null;
    // Primero se apunta en la cuenta, para poder borrarlo todo con ella.
    await _cloud
        .userDoc(uid)
        .set({
          'rooms': FieldValue.arrayUnion([code]),
        }, SetOptions(merge: true))
        .timeout(CloudRepository.timeout);
    if (!(await _get(_me(code))).exists) {
      // Solo el nombre de pila: lo ven los demás jugadores.
      final name = (_cloud.user!.displayName ?? '').trim().split(' ').first;
      await _me(code)
          .set({
            'name': name.isEmpty
                ? 'Jugador'
                : name.substring(0, min(30, name.length)),
            'started': false,
            'score': null,
          })
          .timeout(CloudRepository.timeout);
    }
    return (
      code: code,
      game: MiniGameType.values.byName(data['game'] as String),
      seed: data['seed'] as int,
    );
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _get(
    DocumentReference<Map<String, dynamic>> doc,
  ) => doc
      .get(const GetOptions(source: Source.server))
      .timeout(CloudRepository.timeout);

  /// Las salas en las que se ha entrado, la última primero.
  Stream<List<String>> mine() => _cloud
      .userDoc(uid)
      .snapshots()
      .map(
        (doc) => [
          ...(doc.data()?['rooms'] as List? ?? const [])
              .cast<String>()
              .reversed,
        ],
      );

  /// Los jugadores de la sala, de mayor a menor puntuación.
  Stream<List<RoomPlayer>> players(String code) => _room(code)
      .collection('players')
      .snapshots()
      .map(
        (query) => [
          for (final doc in query.docs)
            (
              uid: doc.id,
              name: doc.data()['name'] as String,
              started: doc.data()['started'] as bool,
              score: doc.data()['score'] as int?,
            ),
        ]..sort((a, b) => (b.score ?? -1).compareTo(a.score ?? -1)),
      );

  /// Gasta el único intento. Es una transacción para que sin conexión falle en
  /// vez de quedarse pendiente y gastarlo después.
  Future<bool> start(String code) async {
    try {
      await _db.runTransaction((transaction) async {
        final player = await transaction.get(_me(code));
        if (player.data()?['started'] != false) throw StateError('Ya jugado');
        transaction.update(_me(code), {'started': true});
      }, timeout: CloudRepository.timeout);
      return true;
    } catch (_) {
      return false;
    }
  }

  // Sin esperar respuesta: si no hay conexión, se envía al volver.
  void submit(String code, int score) {
    _me(code).update({'score': score}).ignore();
  }
}
