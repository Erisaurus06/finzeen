import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:finzeen/viewmodels/dashboard_viewmodel.dart';
import 'package:finzeen/models/transaction.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: transactionsAsync.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: () async => ref.invalidate(transactionsProvider),
                ),
                SliverAppBar.large(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  title: Text(
                    'Historial de Movimientos',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
                SliverFillRemaining(
                  child: _buildEmptyState(
                    isDark,
                    primaryColor,
                    Icons.receipt_long_rounded,
                    'Sin Historial',
                    'Aún no tienes movimientos registrados.',
                  ),
                ),
              ],
            );
          }

          final sortedTransactions = List<Transaction>.from(transactions)
            ..sort((a, b) => b.date.compareTo(a.date));

          // Filtro de Búsqueda
          final filteredTransactions = sortedTransactions
              .where(
                (tx) =>
                    tx.description.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ) ||
                    tx.category.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ),
              )
              .toList();

          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverRefreshControl(
                onRefresh: () async => ref.invalidate(transactionsProvider),
              ),
              SliverAppBar.large(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text(
                  'Historial de Movimientos',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // -- BARRA DE BÚSQUEDA GLASSMORPHISM --
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20.0, 0.0, 20.0, 16.0),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Buscar por nombre o categoría...',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white30 : Colors.black38,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.black.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),
              ),

              // RESULTADOS O ESTADO VACÍO DE BÚSQUEDA
              if (filteredTransactions.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(
                    isDark,
                    primaryColor,
                    Icons.search_off_rounded,
                    'Sin resultados',
                    'No encontramos transacciones para "$_searchQuery".',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 8.0,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final tx = filteredTransactions[index];
                      return _buildPremiumTransactionCard(
                        context,
                        ref,
                        tx,
                        isDark,
                      );
                    }, childCount: filteredTransactions.length),
                  ),
                ),
            ],
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).primaryColor,
          ),
        ),
        error: (err, stack) => Center(
          child: Text(
            'Error: $err',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
        ),
      ),
    );
  }

  // MÓDULO: ESTADOS VACÍOS PREMIUM (UI/UX)
  Widget _buildEmptyState(
    bool isDark,
    Color primaryColor,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: isDark ? Colors.white24 : Colors.black26,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white54 : Colors.black54,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumTransactionCard(
    BuildContext context,
    WidgetRef ref,
    Transaction tx,
    bool isDark,
  ) {
    final formattedAmount = NumberFormat.currency(
      locale: 'es_MX',
      symbol: '\$',
    ).format(tx.amount);
    final displayAmount = tx.isIncome
        ? '+$formattedAmount'
        : '-$formattedAmount';
    final formattedDate = DateFormat('dd MMM yyyy • HH:mm').format(tx.date);

    return Dismissible(
      key: Key(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(20.0),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: const Icon(
          Icons.delete_sweep_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
      confirmDismiss: (direction) async {
        HapticFeedback.mediumImpact(); // Vibración al intentar borrar
        return true;
      },
      onDismissed: (direction) {
        ref.read(transactionsProvider.notifier).deleteTransaction(tx);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Movimiento eliminado'),
            behavior: SnackBarBehavior.floating, // Flotante premium
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.black87,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          onTap: () {
            HapticFeedback.selectionClick();
            _showTransactionDetails(
              context,
              tx,
              isDark,
              Theme.of(context).primaryColor,
            );
          },
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20.0,
            vertical: 10.0,
          ),
          leading: CircleAvatar(
            backgroundColor: tx.isIncome
                ? const Color(0xFF22C55E).withOpacity(0.15)
                : const Color(0xFFEF4444).withOpacity(0.15),
            radius: 24,
            child: Icon(
              tx.isIncome
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              color: tx.isIncome
                  ? const Color(0xFF22C55E)
                  : const Color(0xFFEF4444),
              size: 24,
            ),
          ),
          title: Text(
            tx.description,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          subtitle: Text(
            formattedDate,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
          trailing: Text(
            displayAmount,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: tx.isIncome
                  ? const Color(0xFF22C55E)
                  : const Color(0xFFEF4444),
            ),
          ),
        ),
      ),
    );
  }

  void _showTransactionDetails(
    BuildContext context,
    Transaction tx,
    bool isDark,
    Color primaryColor,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Transparente para el Glassmorphism
      builder: (context) {
        final formattedAmount = NumberFormat.currency(
          locale: 'es_MX',
          symbol: '\$',
        ).format(tx.amount);
        final displayAmount = tx.isIncome
            ? '+$formattedAmount'
            : '-$formattedAmount';
        final formattedDate = DateFormat(
          'dd MMMM yyyy • HH:mm',
        ).format(tx.date);
        final color = tx.isIncome
            ? const Color(0xFF22C55E)
            : const Color(0xFFEF4444);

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
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Píldora de arrastre
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Icono Premium
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: color.withOpacity(0.15),
                    child: Icon(
                      tx.isIncome
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: color,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    tx.description,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    displayAmount,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Detalles estructurados
                  _buildDetailRow(
                    'Categoría',
                    tx.category,
                    Icons.category_rounded,
                    isDark,
                  ),
                  const Divider(height: 32),
                  _buildDetailRow(
                    'Fecha',
                    formattedDate,
                    Icons.calendar_today_rounded,
                    isDark,
                  ),
                  const Divider(height: 32),
                  _buildDetailRow(
                    'Estado',
                    'Registrado',
                    Icons.check_circle_rounded,
                    isDark,
                    iconColor: const Color(0xFF22C55E),
                  ),
                  const SizedBox(height: 40),
                  // Botón Cerrar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark
                            ? Colors.white.withOpacity(0.1)
                            : Colors.black.withOpacity(0.05),
                        foregroundColor: isDark ? Colors.white : Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Cerrar Detalles',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon,
    bool isDark, {
    Color? iconColor,
  }) {
    return Row(
      children: [
        Icon(icon, color: iconColor ?? Colors.grey, size: 24),
        const SizedBox(width: 16),
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }
}
