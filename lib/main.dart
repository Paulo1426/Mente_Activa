import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services.dart';
import 'screens/home_screen.dart';
import 'theme/liquid_glass_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final services = AppServices(await SharedPreferences.getInstance());
  runApp(MenteActivaApp(services: services));
  // Sin esperar: los anuncios no deben retrasar el arranque.
  unawaited(services.ads.init());
}

class MenteActivaApp extends StatelessWidget {
  const MenteActivaApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: services.settings,
    builder: (context, _) => MaterialApp(
      title: 'Mente Activa',
      debugShowCheckedModeBanner: false,
      theme: buildLiquidGlassTheme(),
      darkTheme: buildLiquidGlassTheme(oscuro: true),
      themeMode: services.settings.themeMode,
      home: HomeScreen(services: services),
    ),
  );
}
