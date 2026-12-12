# Mente Activa

Juego de entrenamiento cerebral hecho en Flutter para Android: cálculo, memoria
y atención en sesiones cortas, con un entrenamiento diario y racha.

## Juegos

| Juego | Habilidad |
|---|---|
| Operación Relámpago | Cálculo contra reloj, 5 niveles |
| Secuencia Luminosa | Repetir secuencias cada vez más largas |
| Encuentra el Diferente | Detectar la figura distinta en la cuadrícula |

## Ejecutar

```sh
flutter pub get
flutter run
flutter test
```

## Código

- `lib/logic/`: motores de los juegos, sin interfaz.
- `lib/game/` y `lib/screens/`: pantallas.
- `lib/data/`: modelos y guardado local.
- `lib/theme/` y `lib/widgets/liquid_glass/`: estilo Liquid Glass
  (ver `liquid-glass.md`).

## Antes de publicar

- Cambiar los ID de prueba de AdMob en `lib/core/ads.dart` y en
  `AndroidManifest.xml`.
- Firmar la versión de lanzamiento con una clave propia.
- Añadir política de privacidad y el formulario de consentimiento de anuncios.
