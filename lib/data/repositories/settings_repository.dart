import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository extends ChangeNotifier {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  bool get haptics => _prefs.getBool('vibracion') ?? true;

  set haptics(bool value) {
    _prefs.setBool('vibracion', value);
    notifyListeners();
  }

  ThemeMode get themeMode => ThemeMode.values[_prefs.getInt('tema') ?? 0];

  set themeMode(ThemeMode value) {
    _prefs.setInt('tema', value.index);
    notifyListeners();
  }

  /// Toque suave al acertar y vibración al fallar.
  void buzz(bool ok) {
    if (!haptics) return;
    ok ? HapticFeedback.lightImpact() : HapticFeedback.vibrate();
  }
}
