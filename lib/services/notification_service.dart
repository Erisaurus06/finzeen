import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:math';
import 'dart:async';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Timer? _testTimer;

  Future<void> init() async {
    // Configuramos el icono nativo que generaste con flutter_launcher_icons
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/launcher_icon');
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _notificationsPlugin.initialize(initSettings);

    // Solicitamos permiso explícito en dispositivos modernos (Android 13+ / iOS)
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    await androidImplementation?.requestNotificationsPermission();

    // Activamos el temporizador automático en segundo plano
    await scheduleDailyTip();
  }

  // MÓDULO: TIMER AUTOMÁTICO DIARIO
  Future<void> scheduleDailyTip() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'finzeen_daily_tips',
          'Tips Automáticos',
          channelDescription: 'Recordatorios financieros programados.',
          importance: Importance.max,
          priority: Priority.high,
          color: Color(0xFF047857), // Verde esmeralda
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notificationsPlugin.periodicallyShow(
      100, // ID fijo para que no se duplique
      'Tu Tip Diario 🤖',
      '¡Hola! ¿Ya registraste tus movimientos de hoy? Mantén tus finanzas saludables.',
      RepeatInterval.daily,
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // MÓDULO: TIMER PROGRAMABLE (PERSONALIZADO)
  void startCustomTestTimer(Duration interval) {
    _testTimer?.cancel();
    _testTimer = Timer.periodic(interval, (timer) async {
      await showFinancialTip();
    });
  }

  void stopCustomTestTimer() {
    _testTimer?.cancel();
    _testTimer = null;
  }

  Future<void> showFinancialTip() async {
    final tips = [
      '💰 Regla 50/30/20: 50% necesidades, 30% deseos, 20% ahorro.',
      '📉 Evita los gastos hormiga: Ese café diario suma mucho a fin de mes.',
      '🚀 Invierte tu ahorro: El dinero bajo el colchón pierde valor por la inflación.',
      '📊 Revisa tu Finzeen: ¿Ya registraste tus gastos de hoy?',
      '💡 Tip de riqueza: Págate a ti mismo primero apartando tu ahorro al recibir tu sueldo.',
      '📈 Diversifica tus inversiones para reducir riesgos.',
      '🛍️ Antes de comprar, pregúntate: ¿Lo necesito o solo lo quiero?',
      '💰 Ahorra un porcentaje fijo de tu ingreso cada mes.',
      '📉 Controla tus suscripciones: Cancela las que no uses.',
      '🚫 Evita las deudas de alto interés, como las tarjetas de crédito.',
    ];
    final tip = tips[Random().nextInt(tips.length)];

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'finzeen_tips_channel',
          'Asistente Financiero',
          channelDescription: 'Recomendaciones financieras para tu día a día.',
          importance: Importance.max,
          priority: Priority.high,
          color: Color(0xFF047857), // Verde esmeralda de tu marca
          enableLights: true,
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentSound: true,
        presentBadge: true,
        presentAlert: true,
      ),
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecond, // ID único para que no se sobreescriban
      'Asistente Finzeen 🤖',
      tip,
      platformDetails,
    );
  }

  // MÓDULO: NOTIFICACIONES DE AUTENTICACIÓN
  Future<void> showAuthNotification({required bool isLogin}) async {
    final title = isLogin ? '¡Bienvenido de nuevo! 🎉' : 'Sesión cerrada 👋';
    final body = isLogin
        ? 'Has iniciado sesión correctamente en Finzeen.'
        : 'Has cerrado tu sesión de forma segura. ¡Vuelve pronto!';

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'finzeen_auth_channel',
          'Autenticación',
          channelDescription: 'Notificaciones de inicio y cierre de sesión.',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFF047857),
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notificationsPlugin.show(
      isLogin ? 200 : 201, // ID único dependiendo de la acción
      title,
      body,
      platformDetails,
    );
  }
}
