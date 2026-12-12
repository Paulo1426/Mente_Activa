import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta "arcade 8-bit sobre papel de nubes".
class AppColors {
  // Único color de acción: botones principales, énfasis, estados activos.
  static const signalOrange = Color(0xFFFF6B35);
  static const emberCrust = Color(0xFF6C3200);
  // Fondo gris claro de la app.
  static const cloudMist = Color(0xFFF5F5F5);
  static const graphiteInk = Color(0xFF232629);
  static const paperWhite = Color(0xFFFFFFFF);
  static const slatePencil = Color(0xFF5C6066);
  static const ashMist = Color(0xFF989EA4);
  static const blushShadow = Color(0xFFDBCED0);
  static const midnightInk = Color(0xFF101828);
  static const appWindow = Color(0xFFF5F5F7);
  // Borde marcado de tarjetas sobre el cielo.
  static const cloudEdge = Color(0xFFDCE5E0);
  // Verde de la marca.
  static const verde = Color(0xFF2ECC71);
}

/// Neutros que cambian entre modo claro y oscuro. Los acentos de marca
/// (naranja y verde) siguen en [AppColors] y son
/// iguales en los dos modos.
class Paleta extends ThemeExtension<Paleta> {
  const Paleta({
    required this.oscuro,
    required this.fondo,
    required this.superficie,
    required this.tinta,
    required this.tintaSuave,
    required this.borde,
    required this.apagado,
    required this.ventana,
    required this.vidrio,
    required this.brillo,
  });

  static const claro = Paleta(
    oscuro: false,
    fondo: AppColors.cloudMist,
    superficie: AppColors.paperWhite,
    tinta: AppColors.graphiteInk,
    tintaSuave: AppColors.slatePencil,
    borde: AppColors.cloudEdge,
    apagado: AppColors.ashMist,
    ventana: AppColors.appWindow,
    vidrio: Colors.white,
    brillo: Colors.white,
  );

  static const noche = Paleta(
    oscuro: true,
    fondo: Color(0xFF121417),
    superficie: Color(0xFF1E2126),
    tinta: Color(0xFFECEEF0),
    tintaSuave: Color(0xFFA4AAB0),
    borde: Color(0xFF353A42),
    apagado: Color(0xFF6B7178),
    ventana: Color(0xFF1A1D21),
    // Vidrio ahumado: mismas opacidades que el claro, sobre gris oscuro.
    vidrio: Color(0xFF262A31),
    brillo: Color(0xFF7A828C),
  );

  final bool oscuro;
  final Color fondo;
  final Color superficie;
  final Color tinta;
  final Color tintaSuave;
  final Color borde;
  final Color apagado;
  final Color ventana;
  // Relleno del vidrio y luz de sus bordes.
  final Color vidrio;
  final Color brillo;

  /// Color de acento ajustado para usarlo en textos: en claro se oscurece
  /// porque los amarillos no se leen sobre fondo claro; en oscuro casi
  /// no cambia porque los acentos ya contrastan.
  Color tonoTexto(Color acento) =>
      oscuro ? legible(acento) : Color.lerp(acento, tinta, 0.4)!;

  /// En oscuro aclara los colores muy apagados (negro tinta, verde azulado
  /// profundo, azul medianoche) hasta que se vean sobre el fondo; en claro
  /// los deja igual.
  Color legible(Color c) {
    if (!oscuro) return c;
    var r = c;
    for (var i = 0; i < 10 && r.computeLuminance() < 0.22; i++) {
      r = Color.lerp(r, tinta, 0.12)!;
    }
    return r;
  }

  @override
  Paleta copyWith() => this;

  @override
  Paleta lerp(Paleta? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

extension PaletaDeContexto on BuildContext {
  Paleta get paleta => Theme.of(this).extension<Paleta>() ?? Paleta.claro;
}

const radioVidrio = 16.0;

ThemeData buildAppTheme({bool oscuro = false}) {
  final p = oscuro ? Paleta.noche : Paleta.claro;
  final scheme = ColorScheme(
    brightness: oscuro ? Brightness.dark : Brightness.light,
    primary: p.tinta,
    onPrimary: p.superficie,
    primaryContainer: p.fondo,
    onPrimaryContainer: p.tinta,
    secondary: AppColors.signalOrange,
    onSecondary: AppColors.paperWhite,
    secondaryContainer: p.fondo,
    onSecondaryContainer: p.tinta,
    tertiary: AppColors.emberCrust,
    onTertiary: AppColors.paperWhite,
    surface: p.fondo,
    onSurface: p.tinta,
    onSurfaceVariant: p.tintaSuave,
    surfaceContainerLowest: p.superficie,
    surfaceContainerLow: p.superficie,
    surfaceContainer: p.superficie,
    surfaceContainerHigh: p.superficie,
    surfaceContainerHighest: p.ventana,
    outline: p.apagado,
    outlineVariant: p.borde,
    error: const Color(0xFFD92D20),
    onError: AppColors.paperWhite,
  );

  // Manrope para todo lo que se lee; Jersey 10 (pixel) solo para títulos
  // grandes, nunca en textos chicos.
  final base = GoogleFonts.manropeTextTheme(
    ThemeData(brightness: scheme.brightness).textTheme,
  );
  TextStyle pixel(TextStyle? s, double size) => GoogleFonts.jersey10(
    textStyle: s,
    fontSize: size,
    height: 1,
    // Letras pixel separadas: más legibles que juntas.
    letterSpacing: size * 0.04,
  );
  // Manrope con un poco más de aire entre letras para leer mejor.
  TextStyle? aire(TextStyle? s) =>
      s?.copyWith(letterSpacing: (s.letterSpacing ?? 0) + 0.4);
  TextStyle? peso(TextStyle? s, FontWeight w) =>
      aire(s)?.copyWith(fontWeight: w);
  // Azul de los títulos: marino en claro, celeste en
  // oscuro para que se lea sobre el fondo.
  final titulos = oscuro ? const Color(0xFF9CC8F7) : const Color(0xFF123A7A);
  final conTitulos = base
      .copyWith(
        displayLarge: pixel(base.displayLarge, 96),
        displayMedium: pixel(base.displayMedium, 72),
        displaySmall: pixel(base.displaySmall, 60),
        headlineLarge: pixel(base.headlineLarge, 48),
        headlineMedium: pixel(base.headlineMedium, 42),
        headlineSmall: pixel(base.headlineSmall, 36),
        titleLarge: peso(base.titleLarge, FontWeight.w700),
        titleMedium: peso(base.titleMedium, FontWeight.w700),
        titleSmall: peso(base.titleSmall, FontWeight.w600),
        labelLarge: peso(base.labelLarge, FontWeight.w600),
        bodyLarge: peso(base.bodyLarge, FontWeight.w400),
        bodyMedium: peso(base.bodyMedium, FontWeight.w400),
        bodySmall: aire(base.bodySmall),
        labelMedium: aire(base.labelMedium),
        labelSmall: aire(base.labelSmall),
      )
      .apply(bodyColor: p.tinta, displayColor: titulos);
  // Los títulos medianos también van en azul.
  final textTheme = conTitulos.copyWith(
    titleLarge: conTitulos.titleLarge?.copyWith(color: titulos),
    titleMedium: conTitulos.titleMedium?.copyWith(color: titulos),
  );

  // Controles con esquinas de 6px; tarjetas de 16px.
  final control = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(6),
  );
  const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: p.borde),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    extensions: [p],
    scaffoldBackgroundColor: p.fondo,
    textTheme: textTheme,
    // Transición suave (deslizar + desvanecer) entre pantallas.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.fondo,
      foregroundColor: p.tinta,
      // Iconos de la barra de estado legibles sobre el fondo de cada modo.
      systemOverlayStyle: oscuro
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: pixel(base.titleLarge, 36).copyWith(color: titulos),
    ),
    cardTheme: CardThemeData(
      color: p.superficie.withValues(alpha: 0.82),
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: const Color(0x330F2234),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioVidrio),
        side: BorderSide(color: p.borde, width: 1.2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      // Naranja es el único color de acción.
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.signalOrange,
        foregroundColor: AppColors.paperWhite,
        disabledBackgroundColor: p.borde,
        disabledForegroundColor: p.tintaSuave,
        shape: control,
        padding: buttonPadding,
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: p.superficie.withValues(alpha: 0.75),
        foregroundColor: p.tinta,
        side: BorderSide(color: p.borde, width: 1.2),
        shape: control,
        padding: buttonPadding,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.tinta,
        shape: control,
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(shape: control),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.superficie.withValues(alpha: 0.85),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.signalOrange, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.fondo,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.superficie,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shadowColor: const Color(0x330F2234),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioVidrio),
        side: BorderSide(color: p.borde),
      ),
    ),
    dividerTheme: DividerThemeData(color: p.borde),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: AppColors.signalOrange,
      linearTrackColor: p.borde,
    ),
    snackBarTheme: SnackBarThemeData(
      // Invertido respecto al fondo para que destaque en los dos modos.
      backgroundColor: p.tinta,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: p.superficie),
      shape: control,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
