import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_profile.dart';

/// Progreso del jugador, guardado en el teléfono.
class StatsRepository extends ValueNotifier<PlayerProfile> {
  StatsRepository(this._prefs) : super(_read(_prefs));

  static const _key = 'perfil';

  final SharedPreferences _prefs;

  static PlayerProfile _read(SharedPreferences prefs) {
    final raw = prefs.getString(_key);
    if (raw == null) return const PlayerProfile();
    try {
      return PlayerProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Se guarda aparte para no perderlo al escribir el perfil nuevo.
      prefs.setString('${_key}_ilegible', raw);
      return const PlayerProfile();
    }
  }

  void save(PlayerProfile profile) {
    value = profile;
    _prefs.setString(_key, jsonEncode(profile.toJson()));
  }
}
