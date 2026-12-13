import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services.dart';
import 'data/repositories/cloud_repository.dart';
import 'screens/home_screen.dart';
import 'theme/liquid_glass_theme.dart';
import 'widgets/ajuste.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  final services = AppServices(prefs);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    try {
      await Firebase.initializeApp();
      services.cloud = CloudRepository(prefs, services.stats);
    } catch (error) {
      debugPrint('Sin Firebase: $error');
    }
  }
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
      builder: (context, child) => Lienzo(child: child!),
      home: HomeScreen(services: services),
    ),
  );
}
