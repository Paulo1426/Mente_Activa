# Mente Activa

Juego de entrenamiento cerebral hecho en Flutter para Android: cálculo, memoria
y atención en sesiones cortas, con un entrenamiento diario y racha. Con una
cuenta de Google (opcional) el progreso se guarda en la nube y se puede competir
en salas.

## Juegos

| Juego | Habilidad |
|---|---|
| Operación Relámpago | Cálculo contra reloj, 5 niveles |
| Secuencia Luminosa | Repetir secuencias cada vez más largas |
| Encuentra el Diferente | Detectar la figura distinta en la cuadrícula |

## Firebase

`android/app/google-services.json` no está en el repositorio. Descárgalo de la
consola de Firebase (Configuración del proyecto → Tus apps) y ponlo ahí; sin él
no compila la app de Android. En la consola hacen falta:

- Authentication con el proveedor Google.
- Una base de datos de Firestore.
- Las reglas de `firestore.rules`:
  `firebase deploy --only firestore:rules --project mente-activa-19652`

## Ejecutar

```sh
flutter pub get
flutter run
flutter test
```

La cuenta, las reglas y las salas se prueban contra los emuladores de Firebase,
con un emulador de Android abierto:

```sh
firebase emulators:exec --project mente-activa-19652 --only auth,firestore "flutter test integration_test -d emulator-5554"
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
