import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finzeen/viewmodels/dashboard_viewmodel.dart';
import '../models/transaction.dart';
import 'package:intl/intl.dart';
import 'package:finzeen/views/currency_converter_screen.dart';
import 'package:finzeen/views/calculator_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchar el provider de transacciones
    final transactionsAsync = ref.watch(transactionsProvider);
    final recentTransactions = ref.watch(recentTransactionsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título
              Text(
                'Resumen Financiero',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'serif',
                ),
              ),
              const SizedBox(height: 30),

              // Lógica de Datos con manejo de Estado Asíncrono
              Expanded(
                child: transactionsAsync.when(
                  data: (transactions) {
                    double ingresos = 0.0;
                    double gastos = 0.0;
                    double ingresosMes = 0.0;
                    double gastosMes = 0.0;
                    final now = DateTime.now();

                    for (final tx in transactions) {
                      if (tx.isIncome) {
                        ingresos += tx.amount;
                        if (tx.date.month == now.month &&
                            tx.date.year == now.year)
                          ingresosMes += tx.amount;
                      } else {
                        gastos += tx.amount;
                        if (tx.date.month == now.month &&
                            tx.date.year == now.year)
                          gastosMes += tx.amount;
                      }
                    }

                    final balance = ingresos - gastos;

                    // Lógica de Salud Financiera (Regla de presupuesto)
                    double porcentajeGasto = ingresosMes > 0
                        ? (gastosMes / ingresosMes).clamp(0.0, 1.0)
                        : (gastosMes > 0 ? 1.0 : 0.0);
                    Color saludColor = porcentajeGasto < 0.5
                        ? const Color(0xFF22C55E)
                        : (porcentajeGasto < 0.8
                              ? Colors.orange
                              : const Color(0xFFEF4444));
                    String saludTexto = porcentajeGasto < 0.5
                        ? 'Excelente ahorro'
                        : (porcentajeGasto < 0.8
                              ? 'Gasto moderado'
                              : '¡Peligro de sobregiro!');
                    IconData saludIcono = porcentajeGasto < 0.5
                        ? Icons.sentiment_very_satisfied_rounded
                        : (porcentajeGasto < 0.8
                              ? Icons.sentiment_neutral_rounded
                              : Icons.sentiment_dissatisfied_rounded);

                    return RefreshIndicator(
                      color: primaryColor,
                      onRefresh: () async {
                        ref.invalidate(
                          transactionsProvider,
                        ); // Recarga los datos desde la BD
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Tarjeta de Resumen
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withOpacity(0.05)
                                    : Colors.white.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withOpacity(0.1)
                                      : Colors.white,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0,
                                          end: ingresos,
                                        ),
                                        duration: const Duration(
                                          milliseconds: 1200,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, value, child) {
                                          return Text(
                                            'Ingresos Totales: ${NumberFormat.currency(locale: 'es_MX', symbol: '\$').format(value)}',
                                            style: TextStyle(
                                              color: primaryColor,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 10),
                                      TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0,
                                          end: gastos,
                                        ),
                                        duration: const Duration(
                                          milliseconds: 1200,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, value, child) {
                                          return Text(
                                            'Gastos Totales: ${NumberFormat.currency(locale: 'es_MX', symbol: '\$').format(value)}',
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.redAccent
                                                  : Colors.red.shade700,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 10),
                                      TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0,
                                          end: balance,
                                        ),
                                        duration: const Duration(
                                          milliseconds: 1500,
                                        ),
                                        curve: Curves.elasticOut,
                                        builder: (context, value, child) {
                                          return Text(
                                            'Balance Actual: ${NumberFormat.currency(locale: 'es_MX', symbol: '\$').format(value)}',
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Indicador de Salud Financiera (Nuevo Módulo Premium)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        saludIcono,
                                        color: saludColor,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Salud Financiera del Mes',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: porcentajeGasto,
                                      minHeight: 12,
                                      backgroundColor: isDark
                                          ? Colors.white12
                                          : Colors.black12,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        saludColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        saludTexto,
                                        style: TextStyle(
                                          color: saludColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${(porcentajeGasto * 100).toStringAsFixed(1)}% gastado',
                                        style: TextStyle(
                                          color: isDark
                                              ? Colors.white54
                                              : Colors.black54,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Botones Rápidos de Acción
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => Navigator.pushNamed(
                                      context,
                                      '/transaction',
                                      arguments: false,
                                    ),
                                    icon: const Icon(
                                      Icons.arrow_downward,
                                      size: 20,
                                    ),
                                    label: const Text('Gasto'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red.shade400,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => Navigator.pushNamed(
                                      context,
                                      '/transaction',
                                      arguments: true,
                                    ),
                                    icon: const Icon(
                                      Icons.arrow_upward,
                                      size: 20,
                                    ),
                                    label: const Text('Ingreso'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),

                            // --- 1. BOTONES DE ACCESO DIRECTO (Herramientas) ---
                            Text(
                              'Herramientas',
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'serif',
                              ),
                            ),
                            const SizedBox(height: 15),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              clipBehavior: Clip
                                  .none, // Permite que las sombras no se corten
                              child: Row(
                                children: [
                                  // Botón Conversor
                                  GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const CurrencyConverterScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 140,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF1E293B)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.05,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: primaryColor
                                                .withOpacity(0.2),
                                            child: Icon(
                                              Icons.currency_exchange_rounded,
                                              color: primaryColor,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Conversor',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ),
                                          const Text(
                                            'Divisas',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Botón Calculadora
                                  GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const CalculatorScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 140,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF1E293B)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.05,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: Colors.purpleAccent
                                                .withOpacity(0.2),
                                            child: const Icon(
                                              Icons.calculate_rounded,
                                              color: Colors.purpleAccent,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Calculadora',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ),
                                          const Text(
                                            'Operaciones',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),

                            // --- 2. HISTORIAL DE TRANSACCIONES (Caja de Scroll Independiente) ---
                            Container(
                              height:
                                  350, // Altura fija para evitar el error de Overflow (RenderFlex)
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF0F172A).withOpacity(0.5)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white12
                                      : Colors.black12,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(20.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Movimientos Recientes',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                        Icon(
                                          Icons.history_rounded,
                                          color: isDark
                                              ? Colors.white54
                                              : Colors.black54,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: recentTransactions.isEmpty
                                        ? Center(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.inbox_rounded,
                                                  size: 48,
                                                  color: isDark
                                                      ? Colors.white24
                                                      : Colors.black26,
                                                ),
                                                const SizedBox(height: 16),
                                                Text(
                                                  'Aún no hay movimientos',
                                                  style: TextStyle(
                                                    color: isDark
                                                        ? Colors.white54
                                                        : Colors.black54,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        : ListView.builder(
                                            physics:
                                                const BouncingScrollPhysics(),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            itemCount:
                                                recentTransactions.length,
                                            itemBuilder: (context, index) {
                                              return _buildTransactionTile(
                                                recentTransactions[index],
                                                isDark,
                                                primaryColor,
                                              );
                                            },
                                          ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 80,
                            ), // Espacio para el BottomNav
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => Center(
                    child: Text(
                      'Error: $error',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para cada transacción
  Widget _buildTransactionTile(
    Transaction tx,
    bool isDark,
    Color primaryColor,
  ) {
    return Card(
      elevation: 0,
      color: isDark
          ? Colors.white.withOpacity(0.05)
          : Colors.white.withOpacity(0.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: tx.isIncome
              ? primaryColor.withOpacity(0.2)
              : Colors.redAccent.withOpacity(0.2),
          child: Icon(
            tx.isIncome ? Icons.arrow_upward : Icons.arrow_downward,
            color: tx.isIncome ? primaryColor : Colors.redAccent,
          ),
        ),
        title: Text(
          tx.description,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          tx.category,
          style: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
        ),
        trailing: Text(
          '${tx.isIncome ? '+' : '-'}${NumberFormat.currency(locale: 'es_MX', symbol: '\$').format(tx.amount)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: tx.isIncome
                ? (isDark ? const Color(0xFF22C55E) : primaryColor)
                : (isDark ? Colors.redAccent : Colors.red.shade700),
          ),
        ),
      ),
    );
  }
}
