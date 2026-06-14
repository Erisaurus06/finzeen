import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finzeen/views/login_screen.dart';
import 'package:finzeen/views/register_screen.dart';
import 'package:finzeen/views/dashboard_screen.dart';
import 'package:finzeen/views/transaction_form_screen.dart';
import 'package:finzeen/views/main_navigation_screen.dart';
import 'package:finzeen/views/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:finzeen/firebase_options.dart';
import 'package:finzeen/services/notification_service.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String errorMessage = '';

  try {
    await dotenv.load(fileName: ".env"); // Intenta cargar las variables
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ); // Inicializa Firebase de forma segura usando código Dart
    await NotificationService.instance
        .init(); // Enciende el motor de notificaciones
  } catch (e) {
    errorMessage = e.toString(); // Captura el error silencioso
  }

  // Si hubo un error crítico, dibujamos una pantalla de alerta nativa
  if (errorMessage.isNotEmpty) {
    runApp(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF0F172A),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                "🛑 Error Crítico de Arranque:\n\n$errorMessage",
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return; // Detiene la app aquí
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeNotifier = ref.watch(themeProvider.notifier);
    final themeState = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Finzeen',
      debugShowCheckedModeBanner: false,
      theme: themeNotifier.getTheme(),
      themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      // El StreamBuilder actúa como un guardia: verifica la sesión en tiempo real
      home: const AuthWrapper(),
      builder: (context, child) {
        // Envuelve la app para aplicar el factor de escala a todos los widgets de forma segura
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(themeState.textScaleFactor)),
          child: child!,
        );
      },
      onGenerateRoute: (settings) {
        Widget page;
        switch (settings.name) {
          // Mantenemos las rutas por si haces navegación manual
          case '/login':
            page = const LoginScreen();
            break;
          case '/register':
            page = const RegisterScreen();
            break;
          case '/dashboard':
            page = const MainNavigationScreen();
            break;
          case '/transaction':
            final isIncome = settings.arguments as bool? ?? false;
            page = TransactionFormScreen(isIncome: isIncome);
            break;
          default:
            page = const LoginScreen();
        }
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    );
  }
}

// Extraído para evitar que la app regrese al inicio al cambiar el tema (Mantiene el estado)
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  StreamSubscription<User?>? _authSubscription;
  User? _currentUser;
  bool _isBiometricsVerified = false;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      setState(() {
        _currentUser = user;
        if (user == null) {
          _isBiometricsVerified = false;
          _isChecking = false;
        }
      });

      // Si el usuario acaba de iniciar sesión, comprobamos la biometría
      if (user != null && !_isBiometricsVerified && !_isChecking) {
        _verifyBiometrics();
      }
    });
  }

  Future<void> _verifyBiometrics() async {
    setState(() => _isChecking = true);
    final prefs = await SharedPreferences.getInstance();
    final bioEnabled = prefs.getBool('biometrics_enabled') ?? false;

    if (bioEnabled) {
      final localAuth = LocalAuthentication();
      final canCheck =
          await localAuth.canCheckBiometrics ||
          await localAuth.isDeviceSupported();

      if (canCheck) {
        try {
          final didAuth = await localAuth.authenticate(
            localizedReason: 'Protección Finzeen: Usa tu huella para entrar',
            options: const AuthenticationOptions(
              stickyAuth: true,
              biometricOnly: false,
            ),
          );

          if (didAuth) {
            setState(() {
              _isBiometricsVerified = true;
              _isChecking = false;
            });
          } else {
            // Si cancela la biometría, lo sacamos de la sesión inmediatamente
            setState(() => _isChecking = false);
            await FirebaseAuth.instance.signOut();
            await NotificationService.instance.showAuthNotification(
              isLogin: false,
            );
          }
          return;
        } catch (e) {
          // Fallback seguro en caso de error de hardware
          setState(() {
            _isBiometricsVerified = true;
            _isChecking = false;
          });
          return;
        }
      }
    }

    // Si no tiene activada la biometría o su dispositivo no la soporta
    setState(() {
      _isBiometricsVerified = true;
      _isChecking = false;
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return const LoginScreen();
    }

    if (!_isBiometricsVerified) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.fingerprint_rounded,
                size: 80,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
              const SizedBox(height: 24),
              Text(
                'Verificando seguridad...',
                style: TextStyle(
                  fontSize: 18,
                  color: isDark ? Colors.white54 : Colors.black54,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return const MainNavigationScreen();
  }
}
