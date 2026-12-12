import 'package:shared_preferences/shared_preferences.dart';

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
}
