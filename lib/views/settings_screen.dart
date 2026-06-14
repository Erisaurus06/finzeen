import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finzeen/views/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:finzeen/services/database_service.dart';
import 'package:finzeen/viewmodels/dashboard_viewmodel.dart';
import 'package:finzeen/services/notification_service.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final primaryColor = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar.large(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'Ajustes',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 10.0,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // SECCIÓN 1: Confort Visual
                _buildSectionTitle('Confort Visual'),
                _buildSettingsCard(
                  context,
                  children: [
                    ListTile(
                      leading: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: primaryColor,
                      ),
                      title: const Text('Modo Oscuro Confortable'),
                      trailing: CupertinoSwitch(
                        value: themeState.isDarkMode,
                        activeColor: primaryColor,
                        onChanged: (value) =>
                            themeNotifier.toggleDarkMode(value),
                      ),
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 12.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Color de Énfasis',
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                children: [
                                  _buildColorCircle(
                                    const Color(0xFF38BDF8),
                                    themeState,
                                    themeNotifier,
                                  ),
                                  const SizedBox(width: 12),
                                  _buildColorCircle(
                                    const Color(0xFF10B981),
                                    themeState,
                                    themeNotifier,
                                  ),
                                  const SizedBox(width: 12),
                                  _buildColorCircle(
                                    const Color(0xFF8B5CF6),
                                    themeState,
                                    themeNotifier,
                                  ),
                                  const SizedBox(width: 12),
                                  _buildColorCircle(
                                    const Color(0xFFF97316),
                                    themeState,
                                    themeNotifier,
                                  ),
                                  const SizedBox(width: 12),
                                  _buildColorCircle(
                                    const Color(0xFFEC4899),
                                    themeState,
                                    themeNotifier,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // SECCIÓN 2: Tipografía y Accesibilidad
                _buildSectionTitle('Tipografía'),
                _buildSettingsCard(
                  context,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 16.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tamaño de Letra Global',
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          Slider(
                            value: themeState.textScaleFactor,
                            min: 0.8,
                            max: 1.2,
                            divisions: 2,
                            activeColor: primaryColor,
                            inactiveColor: primaryColor.withOpacity(0.2),
                            onChanged: (value) =>
                                themeNotifier.setTextScaleFactor(value),
                          ),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Chica',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Mediana',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Grande',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // SECCIÓN NUEVA: Asistente Inteligente
                _buildSectionTitle('Asistente Inteligente'),
                _buildSettingsCard(
                  context,
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.notifications_active_rounded,
                        color: Colors.amber,
                      ),
                      title: const Text('Recibir Tip Financiero'),
                      subtitle: const Text(
                        'Aprende a manejar mejor tu dinero',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey,
                      ),
                      onTap: () async {
                        HapticFeedback.heavyImpact(); // Fuerte impacto al llamar al asistente
                        await NotificationService.instance.showFinancialTip();
                      },
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    ListTile(
                      leading: const Icon(
                        Icons.timer_rounded,
                        color: Colors.blueAccent,
                      ),
                      title: const Text('Probar Tips (Cada Minuto)'),
                      subtitle: const Text(
                        'Ideal para ver si funcionan las notificaciones programadas',
                        style: TextStyle(fontSize: 12),
                      ),
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        _showProgrammableTipDialog(
                          context,
                          primaryColor,
                          isDark,
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // SECCIÓN NUEVA: Seguridad
                _buildSectionTitle('Seguridad'),
                _buildSettingsCard(
                  context,
                  children: [
                    Consumer(
                      builder: (context, ref, child) {
                        final isBiometricEnabled = ref.watch(
                          biometricsProvider,
                        );
                        return ListTile(
                          leading: const Icon(
                            Icons.fingerprint_rounded,
                            color: Colors.blueAccent,
                          ),
                          title: const Text('Desbloqueo Biométrico'),
                          subtitle: const Text(
                            'Requerir huella al iniciar la app',
                            style: TextStyle(fontSize: 12),
                          ),
                          trailing: CupertinoSwitch(
                            value: isBiometricEnabled,
                            activeColor: primaryColor,
                            onChanged: (value) async {
                              HapticFeedback.lightImpact();
                              if (value) {
                                final localAuth = LocalAuthentication();
                                final canCheck =
                                    await localAuth.canCheckBiometrics ||
                                    await localAuth.isDeviceSupported();
                                if (!canCheck && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Biometría no disponible'),
                                    ),
                                  );
                                  return;
                                }
                              }
                              ref
                                  .read(biometricsProvider.notifier)
                                  .toggle(value);
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // SECCIÓN 3: Gestión de Cuenta y Almacenamiento
                _buildSectionTitle('Cuenta y Datos'),
                _buildSettingsCard(
                  context,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline_rounded),
                      title: const Text('Perfil de Usuario'),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _showUserProfile(context, isDark, primaryColor, ref);
                      },
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    ListTile(
                      leading: const Icon(Icons.currency_exchange_rounded),
                      title: const Text('Conversor de Divisas'),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _showCurrencyConverter(context, isDark, primaryColor);
                      },
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    ListTile(
                      leading: const Icon(
                        Icons.delete_forever_rounded,
                        color: Colors.redAccent,
                      ),
                      title: const Text(
                        'Borrar Todo el Historial',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                      onTap: () => _showClearHistoryDialog(context, ref),
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    ListTile(
                      leading: const Icon(
                        Icons.logout_rounded,
                        color: Colors.redAccent,
                      ),
                      title: const Text(
                        'Cerrar Sesión',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () => _showLogoutDialog(context),
                    ),
                  ],
                ),
                const SizedBox(height: 100), // Espacio para el navbar inferior
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildColorCircle(
    Color color,
    ThemeState state,
    ThemeNotifier notifier,
  ) {
    final isSelected = state.accentColor == color;
    return GestureDetector(
      onTap: () => notifier.setAccentColor(color),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
          boxShadow: isSelected
              ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)]
              : null,
        ),
      ),
    );
  }

  void _showClearHistoryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Borrar Historial Completo'),
        content: const Text(
          '¿Estás seguro de que deseas ELIMINAR todos tus registros financieros? Esta acción borrará el historial de la caché local y de la nube (Firebase). Es irreversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              HapticFeedback.mediumImpact();
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                // 1. Borra de la nube
                await FirebaseDatabase.instance
                    .ref('users/${user.uid}/transactions')
                    .remove();
                // 2. Borra de forma local
                await DatabaseService.instance.clearLocalData();
                // 3. Limpia la pantalla (Riverpod)
                ref.invalidate(transactionsProvider);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Historial eliminado por completo'),
                    ),
                  );
                }
              }
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas salir de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              HapticFeedback.mediumImpact();
              Navigator.pop(context); // Cierra el diálogo
              await DatabaseService.instance
                  .clearLocalData(); // Limpia caché local
              await FirebaseAuth.instance
                  .signOut(); // Cierra sesión en Firebase
              await NotificationService.instance.showAuthNotification(
                isLogin: false,
              ); // Notificación de salida
              // Nota: ¡El StreamBuilder en main.dart detectará la salida y nos mandará al Login automáticamente!
            },
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }

  // --- MÓDULO: PERFIL DE USUARIO PREMIUM ---
  void _showUserProfile(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    WidgetRef ref,
  ) {
    final user = FirebaseAuth.instance.currentUser;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: Container(
            padding: const EdgeInsets.all(32.0),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0F172A).withOpacity(0.85)
                  : Colors.white.withOpacity(0.85),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(40),
              ),
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
                  width: 1.5,
                ),
              ),
            ),
            child: Consumer(
              builder: (context, ref, child) {
                final txAsync = ref.watch(transactionsProvider);
                double totalIncomes = 0;
                double totalExpenses = 0;
                if (txAsync.hasValue) {
                  for (var tx in txAsync.value!) {
                    if (tx.isIncome) {
                      totalIncomes += tx.amount;
                    } else {
                      totalExpenses += tx.amount;
                    }
                  }
                }
                double savings = totalIncomes - totalExpenses;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 32),
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: primaryColor.withOpacity(0.2),
                      child: Icon(
                        Icons.person_rounded,
                        size: 50,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      user?.displayName ?? 'Usuario Finzeen',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user?.email ?? 'correo@ejemplo.com',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // CONTADORES DE AHORRO Y GASTOS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildProfileStat(
                          'Ahorros (Saldo)',
                          savings,
                          Colors.green,
                          isDark,
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey.withOpacity(0.3),
                        ),
                        _buildProfileStat(
                          'Gastos Totales',
                          totalExpenses,
                          Colors.redAccent,
                          isDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Cerrar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileStat(
    String label,
    double amount,
    Color color,
    bool isDark,
  ) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          NumberFormat.currency(locale: 'es_MX', symbol: '\$').format(amount),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // --- MÓDULO: CALCULADORA DE DIVISAS HÍBRIDA ---
  void _showCurrencyConverter(
    BuildContext context,
    bool isDark,
    Color primaryColor,
  ) {
    double amount = 0.0;
    String fromCurrency = 'USD';
    String toCurrency = 'MXN';

    // Tasas de cambio simuladas (En producción se conectarían a una API)
    final rates = {
      'USD': 1.0,
      'MXN': 17.05,
      'EUR': 0.92,
      'GBP': 0.79,
      'JPY': 150.12,
      'COP': 3920.50,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: Container(
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0F172A).withOpacity(0.85)
                  : Colors.white.withOpacity(0.85),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(40),
              ),
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
                  width: 1.5,
                ),
              ),
            ),
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                double convertedAmount =
                    (amount / rates[fromCurrency]!) * rates[toCurrency]!;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.currency_exchange_rounded,
                              color: primaryColor,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Conversor de Divisas',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Input de Cantidad
                        TextField(
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: '0.00',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white30 : Colors.black26,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? const Color(0xFF1E293B)
                                : Colors.black.withOpacity(0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 20,
                            ),
                          ),
                          onChanged: (val) {
                            setState(
                              () => amount = double.tryParse(val) ?? 0.0,
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Selectores de Moneda (Estilo iOS Píldora)
                        Row(
                          children: [
                            Expanded(
                              child: _buildCurrencyDropdown(
                                fromCurrency,
                                rates.keys.toList(),
                                isDark,
                                primaryColor,
                                (val) {
                                  setState(() => fromCurrency = val!);
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              child: Icon(
                                Icons.swap_horiz_rounded,
                                color: isDark ? Colors.white54 : Colors.black54,
                              ),
                            ),
                            Expanded(
                              child: _buildCurrencyDropdown(
                                toCurrency,
                                rates.keys.toList(),
                                isDark,
                                primaryColor,
                                (val) {
                                  setState(() => toCurrency = val!);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Resultado
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Equivale a',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${convertedAmount.toStringAsFixed(2)} $toCurrency',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurrencyDropdown(
    String currentValue,
    List<String> options,
    bool isDark,
    Color primaryColor,
    void Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor),
          isExpanded: true,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          items: options
              .map(
                (String value) =>
                    DropdownMenuItem<String>(value: value, child: Text(value)),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  void _showProgrammableTipDialog(
    BuildContext context,
    Color primaryColor,
    bool isDark,
  ) {
    int durationValue = 1;
    String durationUnit = 'Segundos';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Programar Tips'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Elige cada cuánto quieres recibir notificaciones de prueba:',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        initialValue: durationValue.toString(),
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (val) =>
                            durationValue = int.tryParse(val) ?? 1,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: DropdownButton<String>(
                        value: durationUnit,
                        dropdownColor: isDark
                            ? const Color(0xFF1E293B)
                            : Colors.white,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        isExpanded: true,
                        items: ['Segundos', 'Minutos', 'Horas'].map((
                          String val,
                        ) {
                          return DropdownMenuItem(value: val, child: Text(val));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => durationUnit = val);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              NotificationService.instance.stopCustomTestTimer();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tips programados detenidos 🛑')),
              );
            },
            child: const Text(
              'Detener',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Duration interval;
              if (durationUnit == 'Segundos') {
                interval = Duration(seconds: durationValue);
              } else if (durationUnit == 'Minutos') {
                interval = Duration(minutes: durationValue);
              } else {
                interval = Duration(hours: durationValue);
              }

              NotificationService.instance.startCustomTestTimer(interval);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Tips programados cada $durationValue $durationUnit ⏱️',
                  ),
                ),
              );
            },
            child: const Text('Iniciar'),
          ),
        ],
      ),
    );
  }
}
