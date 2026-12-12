import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_profile.dart';
import 'stats_repository.dart';

/// Cuenta de Google (opcional) y copia del progreso en `users/{uid}`.
class CloudRepository extends ChangeNotifier {
  CloudRepository(
    this._prefs,
    this._stats, {
    Future<AuthCredential?> Function()? credential,
  }) : _credential = credential ?? _googleCredential {
    _stats.addListener(_push);
    sync();
  }

  static const _ownerKey = 'dueno';
  static const timeout = Duration(seconds: 12);

  final SharedPreferences _prefs;
  final StatsRepository _stats;
  // Sustituible en las pruebas, donde no hay cuenta de Google.
  final Future<AuthCredential?> Function() _credential;
  final db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Solo se sube después de haber leído la nube: así nunca se pisa a ciegas.
  String? _pulled;
  // Mientras se cierra o borra la cuenta no se escribe nada.
  bool _leaving = false;

  /// El progreso del teléfono está guardado en la nube.
  bool synced = false;

  User? get user => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
      db.collection('users').doc(uid);

  /// Lee la nube, la une con el teléfono y sube el resultado.
  Future<bool> sync() async {
    final uid = user?.uid;
    if (uid == null || _leaving) return false;
    try {
      final snapshot = await userDoc(
        uid,
      ).get(const GetOptions(source: Source.server)).timeout(timeout);
      if (user?.uid != uid || _leaving) return false;
      final data = snapshot.data()?['profile'] as Map<String, dynamic>?;
      final owner = _prefs.getString(_ownerKey);
      // El progreso que dejó otra cuenta en el teléfono no se mezcla.
      final local = owner == null || owner == uid
          ? _stats.value
          : const PlayerProfile();
      final merged = data == null
          ? local
          : local.merge(PlayerProfile.fromJson(data));
      await _prefs.setString(_ownerKey, uid);
      _pulled = uid;
      _stats.save(merged);
      await _write(uid, merged);
      return _setSynced(true);
    } catch (error) {
      debugPrint('No se pudo sincronizar: $error');
      return _setSynced(false);
    }
  }

  bool _setSynced(bool value) {
    synced = value;
    notifyListeners();
    return value;
  }

  Future<void> _write(String uid, PlayerProfile profile) => userDoc(uid)
      .set({'profile': profile.toJson()}, SetOptions(mergeFields: ['profile']))
      .timeout(timeout);

  // Tras cada partida. Sin conexión, Firestore lo envía cuando vuelva.
  void _push() {
    final uid = user?.uid;
    if (uid == null || _leaving) return;
    if (_pulled != uid) {
      sync();
      return;
    }
    _write(
      uid,
      _stats.value,
    ).then((_) => _setSynced(true), onError: (Object _) => _setSynced(false));
  }

  static Future<void>? _googleReady;

  static Future<void> _prepareGoogle() =>
      _googleReady ??= GoogleSignIn.instance.initialize();

  static Future<AuthCredential?> _googleCredential() async {
    await _prepareGoogle();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      return GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  /// False si el jugador cancela.
  Future<bool> signIn() async {
    final credential = await _credential();
    if (credential == null) return false;
    await _auth.signInWithCredential(credential);
    notifyListeners();
    await sync();
    return true;
  }

  /// Cierra la sesión y deja el teléfono a cero, pero solo si antes pudo
  /// guardar el progreso en la nube.
  Future<bool> signOut() async {
    if (!await sync()) return false;
    _leaving = true;
    try {
      await _auth.signOut();
      await _forget();
      return true;
    } finally {
      _leaving = false;
    }
  }

  /// Borra la nube, la cuenta y el progreso del teléfono. Pide la cuenta de
  /// Google otra vez; false si el jugador cancela.
  Future<bool> deleteAccount() async {
    final current = user;
    if (current == null) return false;
    _leaving = true;
    try {
      final credential = await _credential();
      if (credential == null) return false;
      await current.reauthenticateWithCredential(credential);
      final doc = userDoc(current.uid);
      final data =
          (await doc
                  .get(const GetOptions(source: Source.server))
                  .timeout(timeout))
              .data();
      for (final code in data?['rooms'] as List? ?? const []) {
        await db
            .doc('rooms/$code/players/${current.uid}')
            .delete()
            .timeout(timeout);
      }
      await doc.delete().timeout(timeout);
      await current.delete();
      await _forget();
      return true;
    } finally {
      _leaving = false;
    }
  }

  Future<void> _forget() async {
    _pulled = null;
    synced = false;
    await _prefs.remove(_ownerKey);
    _stats.save(const PlayerProfile());
    try {
      await _prepareGoogle();
      await GoogleSignIn.instance.signOut();
    } catch (error) {
      // La sesión de Firebase ya está cerrada; esto solo olvida la cuenta
      // elegida en Google.
      debugPrint('No se pudo cerrar Google: $error');
    }
    notifyListeners();
  }
}
