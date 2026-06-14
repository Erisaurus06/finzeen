import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1. Definimos la clase que guarda el estado de los ajustes visuales
class ThemeState {
  final bool isDarkMode;
  final Color accentColor;
  final double textScaleFactor;

  ThemeState({
    required this.isDarkMode,
    required this.accentColor,
    required this.textScaleFactor,
  });

  // Método para copiar y modificar el estado sin perder las demás configuraciones
  ThemeState copyWith({
    bool? isDarkMode,
    Color? accentColor,
    double? textScaleFactor,
  }) {
    return ThemeState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      accentColor: accentColor ?? this.accentColor,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
    );
  }
}

// 2. Notificador que maneja el estado y lo guarda/lee de la memoria local
class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier()
    : super(
        ThemeState(
          isDarkMode: false,
          accentColor: const Color(0xFF38BDF8), // Color inicial por defecto
          textScaleFactor: 1.0,
        ),
      ) {
    _loadTheme(); // Cargamos los datos automáticamente al iniciar la app
  }

  // Leer las configuraciones guardadas previamente
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    final isDark = prefs.getBool('isDarkMode') ?? false;
    final colorValue = prefs.getInt('accentColor') ?? 0xFF38BDF8;
    final scale = prefs.getDouble('textScaleFactor') ?? 1.0;

    state = ThemeState(
      isDarkMode: isDark,
      accentColor: Color(colorValue),
      textScaleFactor: scale,
    );
  }

  // Cambiar Modo Oscuro y GUARDAR en memoria
  Future<void> toggleDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDark);
    state = state.copyWith(isDarkMode: isDark);
  }

  // Cambiar Color de Énfasis y GUARDAR en memoria
  Future<void> setAccentColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('accentColor', color.value);
    state = state.copyWith(accentColor: color);
  }

  // Cambiar Tamaño de Letra y GUARDAR en memoria
  Future<void> setTextScaleFactor(double scale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('textScaleFactor', scale);
    state = state.copyWith(textScaleFactor: scale);
  }

  // Generar el ThemeData completo basado en el estado actual
  ThemeData getTheme() {
    if (state.isDarkMode) {
      return ThemeData.dark().copyWith(
        primaryColor: state.accentColor,
        scaffoldBackgroundColor: const Color(
          0xFF0F172A,
        ), // Fondo de tu app oscura
        cardColor: const Color(0xFF1E293B), // Tarjetas en modo oscuro
        colorScheme: ColorScheme.dark(
          primary: state.accentColor,
          secondary: state.accentColor,
        ),
      );
    } else {
      return ThemeData.light().copyWith(
        primaryColor: state.accentColor,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        cardColor: Colors.white,
        colorScheme: ColorScheme.light(
          primary: state.accentColor,
          secondary: state.accentColor,
        ),
      );
    }
  }
}

// 3. Proveedor global de Riverpod al que acceden las demás pantallas
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier();
});
