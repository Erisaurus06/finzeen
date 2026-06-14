# Finzeen - App de Gestión Financiera Premium 💸

Finzeen es una aplicación de gestión financiera de alta gama desarrollada en Flutter. Destaca por su arquitectura **Offline-First**, su sincronización en tiempo real con la nube y una interfaz de usuario fluida con estética "Glassmorphism" que combina lo mejor de iOS y Material Design.

## ✨ Características Principales

*   **UI/UX Premium:** Interfaz de usuario con efectos de cristal esmerilado, animaciones de rebote (Bouncing Scroll), retroalimentación háptica y un diseño altamente pulido.
*   **Seguridad Biométrica:** Protección de grado bancario mediante Huella Dactilar o FaceID al iniciar la aplicación.
*   **Asistente Inteligente:** Notificaciones push locales programadas con tips financieros diarios.
*   **Simulador y Conversor:** Calculadora de proyecciones de ahorro y conversor de divisas en tiempo real.
*   **Offline-First:** Guarda tus transacciones al instante de forma local utilizando **SQLite**, asegurando que la app funcione a la perfección sin conexión a internet.
*   **Sincronización en la Nube:** Conectada a **Firebase Realtime Database**. Tus datos se respaldan automáticamente cuando tienes conexión y se restauran al cambiar de dispositivo.
*   **Autenticación Segura:** Sistema de registro e inicio de sesión gestionado por **Firebase Auth**.
*   **Temas Dinámicos:** Soporte completo para Modo Oscuro/Claro confortable, cambio de colores de énfasis en tiempo real y ajuste dinámico de la tipografía (Accesibilidad).
*   **Gráficos Interactivos:** Visualiza tus gastos con gráficos de pastel interactivos.


## 🛠️ Tecnologías Utilizadas

*   **Framework:** [Flutter](https://flutter.dev/)
*   **Gestión de Estado:** [Riverpod](https://riverpod.dev/) (`flutter_riverpod`)
*   **Base de Datos Local:** Sqflite
*   **Base de Datos en la Nube:** Firebase Realtime Database
*   **Seguridad y Auth:** Firebase Auth, `local_auth`
*   **Gráficas:** `fl_chart`
*   **Herramientas Extra:** `flutter_local_notifications`, `flutter_dotenv`

## ⚙️ Instrucciones de Configuración

Sigue estos pasos **al pie de la letra** para configurar el proyecto en tu entorno local y evitar errores de compilación, pantallas rojas o bloqueos de seguridad de Firebase.

### 1. Configurar Firebase
1. Ve a Firebase Console y crea un nuevo proyecto.
2. Habilita **Firebase Authentication** y activa el método de acceso por **Correo electrónico / Contraseña**.
3. Habilita **Firebase Realtime Database**. Asegúrate de configurar las reglas de seguridad.

### 2. Firmas Digitales SHA-1 y SHA-256 (🚨 CRÍTICO PARA EL LOGIN)
Si omites este paso, el sistema anti-bots de Firebase (reCAPTCHA) bloqueará la creación de cuentas con el error `[ CONFIGURATION_NOT_FOUND ]`.
1. Abre **Android Studio**.
2. Haz clic en **Open** y selecciona **ÚNICAMENTE la carpeta `android`** de este proyecto (`finzeen/android`).
3. Espera a que termine de sincronizar la barra inferior.
4. Abre la pestaña lateral derecha llamada **Gradle** (ícono de elefante).
5. Navega a `android` > `Tasks` > `android` y haz doble clic en **`signingReport`**.
6. En la consola inferior que se abre, busca la sección `Variant: debug` y copia los valores de **SHA1** y **SHA-256**.
7. Ve a la configuración de tu proyecto en Firebase Console > "Tus apps" > Selecciona la app de Android > **"Añadir huella digital"**.
8. Pega ambas firmas y guarda.

### 3. Conectar la App a Firebase (FlutterFire CLI)
Abre tu terminal en la raíz de tu proyecto y ejecuta:
    ```bash
    dart pub global activate flutterfire_cli
    flutterfire configure
    ```
    *(Esto generará automáticamente el archivo `firebase_options.dart` y enlazará tu proyecto a Android, iOS y Web).*

### 4. Configurar Variables de Entorno (.env)

Para proteger la URL de la base de datos de posibles vulnerabilidades, el proyecto utiliza un archivo `.env`.

1.  Crea un archivo llamado exactamente `.env` en la raíz del proyecto (junto a `pubspec.yaml`).
2.  Pega dentro la URL de tu Realtime Database (la encuentras en la consola de Firebase):
    ```env
    FIREBASE_DATABASE_URL=https://tu-proyecto-default-rtdb.firebaseio.com/
    ```

### 5. Ejecutar la Aplicación

¡Todo listo! Conecta un emulador o un dispositivo físico y corre la app:

```bash
flutter run
```

## 📂 Arquitectura del Proyecto

*   `lib/models/`: Clases de datos puras (`User`, `Transaction`).
*   `lib/providers/` / `lib/viewmodels/`: Lógica de estado centralizada con Riverpod y gestión de temas.
*   `lib/services/`: Motor de comunicación con SQLite local y Firebase en la nube (`DatabaseService`).
*   `lib/views/`: Pantallas interactivas y componentes de UI.