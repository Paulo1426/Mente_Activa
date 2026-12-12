import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/cloud_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/stats_repository.dart';
import 'ads.dart';

class AppServices {
  AppServices(SharedPreferences prefs)
    : stats = StatsRepository(prefs),
      settings = SettingsRepository(prefs);

  final StatsRepository stats;
  final SettingsRepository settings;
  final ads = Ads();
  // Null sin Firebase (pruebas, escritorio): se juega solo en el teléfono.
  CloudRepository? cloud;
}
