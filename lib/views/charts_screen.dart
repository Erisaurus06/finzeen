import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:finzeen/viewmodels/dashboard_viewmodel.dart';

class ChartsScreen extends ConsumerStatefulWidget {
  const ChartsScreen({super.key});

  @override
  ConsumerState<ChartsScreen> createState() => _ChartsScreenState();
}

enum ChartType { pie, bar }

class _ChartsScreenState extends ConsumerState<ChartsScreen> {
  String _selectedFilter = 'Este Mes';
  final List<String> _filters = ['Este Mes', 'Mes Pasado', 'Todo'];
  ChartType _chartType = ChartType.pie;

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return transactionsAsync.when(
      data: (transactions) {
        final now = DateTime.now();

        // -- LÓGICA DEL COMPARADOR INTELIGENTE --
        final pastMonth = now.month == 1 ? 12 : now.month - 1;
        final pastYear = now.month == 1 ? now.year - 1 : now.year;
        final pastMonthExpenses = transactions
            .where(
              (tx) =>
                  !tx.isIncome &&
                  tx.date.month == pastMonth &&
                  tx.date.year == pastYear,
            )
            .fold(0.0, (sum, tx) => sum + tx.amount);
        final currentMonthExpenses = transactions
            .where(
              (tx) =>
                  !tx.isIncome &&
                  tx.date.month == now.month &&
                  tx.date.year == now.year,
            )
            .fold(0.0, (sum, tx) => sum + tx.amount);

        final double diffPorcentaje = pastMonthExpenses > 0
            ? ((currentMonthExpenses - pastMonthExpenses) / pastMonthExpenses) *
                  100
            : 0.0;
        final bool gastoMas = diffPorcentaje > 0;

        // 1. Lógica de Filtrado por Chips
        final filteredExpenses = transactions.where((tx) {
          if (tx.isIncome) return false;

          if (_selectedFilter == 'Este Mes') {
            return tx.date.month == now.month && tx.date.year == now.year;
          } else if (_selectedFilter == 'Mes Pasado') {
            final pastMonth = now.month == 1 ? 12 : now.month - 1;
            final pastYear = now.month == 1 ? now.year - 1 : now.year;
            return tx.date.month == pastMonth && tx.date.year == pastYear;
          }
          return true; // 'Todo'
        }).toList();

        // 2. Agrupar por categoría
        final Map<String, double> expensesByCategory = {};
        for (var tx in filteredExpenses) {
          expensesByCategory[tx.category] =
              (expensesByCategory[tx.category] ?? 0) + tx.amount;
        }

        final totalExpenses = expensesByCategory.values.fold(
          0.0,
          (sum, val) => sum + val,
        );

        // Widget de Estado Vacío
        Widget content;
        if (filteredExpenses.isEmpty) {
          content = Center(
            child: Text(
              'Sin gastos registrados en este periodo',
              style: TextStyle(
                fontSize: 18,
                color: isDark ? Colors.white54 : Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        } else {
          // Paleta vibrante
          final baseColors = [
            const Color(0xFF10B981), // Emerald
            const Color(0xFF3B82F6), // Blue
            const Color(0xFFA855F7), // Purple
            const Color(0xFFF97316), // Orange
            const Color(0xFFEC4899), // Pink
          ];

          int colorIndex = 0;
          final pieSections = <PieChartSectionData>[];
          final legendItems = <Widget>[];

          expensesByCategory.forEach((category, amount) {
            final color = baseColors[colorIndex % baseColors.length];
            colorIndex++;
            final percentage = (amount / totalExpenses) * 100;

            pieSections.add(
              PieChartSectionData(
                color: color,
                value: percentage,
                title: '',
                radius: 50,
              ),
            );

            legendItems.add(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        category,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      NumberFormat.currency(
                        locale: 'es_MX',
                        symbol: '\$',
                      ).format(amount),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            );
          });

          content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 250,
                child: _chartType == ChartType.pie
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          PieChart(
                            PieChartData(
                              sectionsSpace: 6,
                              centerSpaceRadius: 70,
                              sections: pieSections,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Gasto Total',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                  fontSize: 14,
                                ),
                              ),
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: 0,
                                  end: totalExpenses,
                                ),
                                duration: const Duration(milliseconds: 1200),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) {
                                  return Text(
                                    NumberFormat.currency(
                                      locale: 'es_MX',
                                      symbol: '\$',
                                    ).format(value),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 22,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      )
                    : BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: expensesByCategory.values.isEmpty
                              ? 100
                              : expensesByCategory.values.reduce(max) * 1.2,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget:
                                    (double value, TitleMeta meta) {
                                      if (value.toInt() >= 0 &&
                                          value.toInt() <
                                              expensesByCategory.keys.length) {
                                        final category = expensesByCategory.keys
                                            .elementAt(value.toInt());
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8.0,
                                          ),
                                          child: Text(
                                            category.length > 6
                                                ? '${category.substring(0, 5)}.'
                                                : category,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: isDark
                                                  ? Colors.white70
                                                  : Colors.black54,
                                            ),
                                          ),
                                        );
                                      }
                                      return const Text('');
                                    },
                              ),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: expensesByCategory.entries.map((e) {
                            int idx = expensesByCategory.keys.toList().indexOf(
                              e.key,
                            );
                            return BarChartGroupData(
                              x: idx,
                              barRods: [
                                BarChartRodData(
                                  toY: e.value,
                                  color: baseColors[idx % baseColors.length],
                                  width: 22,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
              ),
              const SizedBox(height: 32),
              Text(
                'Desglose por Categoría',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              ListView.builder(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(), // Evita conflicto de Scroll
                itemCount: legendItems.length,
                itemBuilder: (context, index) => legendItems[index],
              ),
            ],
          );
        }

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Gráficos',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.pie_chart_rounded,
                                color: _chartType == ChartType.pie
                                    ? primaryColor
                                    : Colors.grey,
                              ),
                              onPressed: () =>
                                  setState(() => _chartType = ChartType.pie),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.bar_chart_rounded,
                                color: _chartType == ChartType.bar
                                    ? primaryColor
                                    : Colors.grey,
                              ),
                              onPressed: () =>
                                  setState(() => _chartType = ChartType.bar),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Chips de Filtro (Row interactivo con AnimatedContainer)
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    alignment: WrapAlignment.spaceBetween,
                    children: _filters.map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedFilter = filter),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark ? primaryColor : Colors.black87)
                                : (isDark
                                      ? Theme.of(context).cardColor
                                      : const Color(0xFFF1F5F9)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            filter,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? Colors.white54 : Colors.black54),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // -- WIDGET DEL COMPARADOR (Premium) --
                  if (pastMonthExpenses > 0)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: gastoMas
                            ? const Color(0xFFEF4444).withOpacity(0.1)
                            : const Color(0xFF22C55E).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: gastoMas
                              ? const Color(0xFFEF4444).withOpacity(0.3)
                              : const Color(0xFF22C55E).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: gastoMas
                                  ? const Color(0xFFEF4444).withOpacity(0.2)
                                  : const Color(0xFF22C55E).withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              gastoMas
                                  ? Icons.trending_up_rounded
                                  : Icons.trending_down_rounded,
                              color: gastoMas
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFF22C55E),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Comparador Mensual',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black54,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  gastoMas
                                      ? 'Gastaste un ${diffPorcentaje.abs().toStringAsFixed(1)}% MÁS que el mes pasado.'
                                      : 'Gastaste un ${diffPorcentaje.abs().toStringAsFixed(1)}% MENOS que el mes pasado.',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black87,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: content,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () =>
          const Center(child: CircularProgressIndicator(color: Colors.black87)),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}
