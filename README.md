# 🧠 Mente Activa

<p align="center">
  <img src="assets/images/logo.webp" alt="Logo de Mente Activa" width="220">
</p>

<h3 align="center">¿Cuánto puede rendir tu mente en cinco minutos?</h3>

Mente Activa es un juego de entrenamiento mental para Android: cálculo, memoria y atención en partidas cortas, con un entrenamiento diario, racha, monedas y salas para competir con tus amigos.

**Calcula. Recuerda. Observa.**

---

## 📥 Descargar Mente Activa

Mente Activa todavía no está publicado en las tiendas oficiales. Mientras tanto, puedes descargar e instalar la última versión directamente desde GitHub.

<p align="center">
  <a href="https://github.com/Paulo1426/Mente_Activa/releases/download/apk-latest/mente_activa.apk">
    <strong>⬇️ DESCARGAR MENTE ACTIVA PARA ANDROID (APK)</strong>
  </a>
</p>

<p align="center">
  <img src="https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=https%3A%2F%2Fgithub.com%2FPaulo1426%2FMente_Activa%2Freleases%2Fdownload%2Fapk-latest%2Fmente_activa.apk" alt="Código QR para descargar el APK de Mente Activa" width="220">
  <br>
  <em>Escanea el código QR para descargar el APK</em>
</p>

¿Tu teléfono es antiguo (32 bits) y el archivo no se instala? Usa [`mente_activa_32bits.apk`](https://github.com/Paulo1426/Mente_Activa/releases/download/apk-latest/mente_activa_32bits.apk).

### ¿Cómo instalarlo?

1. Descarga el archivo APK desde tu teléfono Android.
2. Abre el archivo descargado.
3. Si Android lo pide, permite instalar desde esa fuente. Puede avisarte de que la app no viene de Play Store.
4. Completa la instalación y empieza a jugar.

---

## 🎮 Los juegos

| Juego | Habilidad | En qué consiste |
|---|---|---|
| ➗ Operación Relámpago | Cálculo | Elegir el resultado correcto antes de que se acabe el tiempo. |
| 🟪 Secuencia Luminosa | Memoria | Repetir una secuencia de casillas cada vez más larga. |
| 👁️ Encuentra el Diferente | Atención | Encontrar la figura distinta en una cuadrícula que crece. |

Los tres suben de nivel a medida que aciertas. En cálculo y memoria tienes tres vidas y, si las pierdes, puedes ver un anuncio para seguir con una más; en atención no hay vidas, pero cada fallo resta puntos.

## 🔥 Entrenamiento diario

Los tres juegos seguidos, en un orden que cambia cada día. Al completarlo ganas monedas y alargas tu racha. En **Estadísticas** ves tu mejor puntuación en cada juego, tus rachas y tu total.

## 👥 Salas

Compite con quien quieras en un mismo juego:

1. Inicia sesión y toca **Competir en salas**.
2. Crea una sala y comparte su código con **Invitar**, o entra con el código que te pasen.
3. Cada jugador tiene **un solo intento**, con las mismas preguntas para todos.
4. La clasificación se actualiza en vivo.

## ☁️ Cuenta y progreso

Se puede jugar sin cuenta. Si inicias sesión con Google, tu progreso se guarda en la nube y lo recuperas en otro teléfono.

Se guardan tu nombre, tu correo y tu progreso. En las salas los demás solo ven tu nombre de pila. Desde la propia app puedes cerrar sesión o borrar la cuenta con sus datos.

---

## 🛠️ Para desarrollar

Hecho con Flutter, con estilo Liquid Glass.

### Firebase

`android/app/google-services.json` no está en el repositorio. Descárgalo de la consola de Firebase (Configuración del proyecto → Tus apps) y ponlo ahí; sin él no compila la app de Android. En la consola hacen falta:

- Authentication con el proveedor Google.
- Una base de datos de Firestore.
- Las reglas de `firestore.rules`: `firebase deploy --only firestore:rules --project mente-activa-19652`

### Ejecutar y probar

```sh
flutter pub get
flutter run
flutter test
```

La cuenta, las reglas y las salas se prueban contra los emuladores de Firebase, con un emulador de Android abierto:

```sh
firebase emulators:exec --project mente-activa-19652 --only auth,firestore "flutter test integration_test -d emulator-5554"
```

### Firma

La versión de lanzamiento se firma con la clave indicada en `android/key.properties` (no se publica):

```properties
storeFile=ruta/a/la/clave.jks
storePassword=…
keyAlias=subida
keyPassword=…
```

Sin ese archivo se firma con la de depuración, que Play Store no acepta. El SHA-1 de la clave tiene que estar registrado en Firebase para que funcione el inicio con Google.

### Generar el APK

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

Sale un APK por arquitectura en `build/app/outputs/flutter-apk/`. El que se publica como `mente_activa.apk` es el `arm64-v8a`.

Para Play Store se genera un AAB:

```sh
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

**Guarda `build/symbols` de cada versión publicada** fuera de `build/` (por ejemplo en `symbols/<versión>/`, que Git ignora): sin ellos no se pueden leer los errores de la app ofuscada.

```sh
flutter symbolize -i error.txt -d symbols/1.0.0+1/app.android-arm64.symbols
```

### Código

- `lib/logic/`: motores de los juegos, sin interfaz.
- `lib/game/` y `lib/screens/`: pantallas.
- `lib/data/`: modelos, guardado local, nube y salas.
- `lib/widgets/ajuste.dart`: hace que todo quepa sin scroll en cualquier pantalla.

### Antes de publicar en Play Store

- Cambiar los ID de prueba de AdMob en `lib/core/ads.dart` y en `AndroidManifest.xml`.
- Registrar en Firebase el SHA-1 de la clave de firma de Google Play (aparece en Play Console tras subir el primer AAB).
- Añadir política de privacidad y el formulario de consentimiento de anuncios.
