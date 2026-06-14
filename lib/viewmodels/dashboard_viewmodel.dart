import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

// Notificador que gestiona el estado asíncrono leyendo y escribiendo desde Sqflite
class TransactionsNotifier extends AsyncNotifier<List<Transaction>> {
  @override
  Future<List<Transaction>> build() async {
    // 1. Carga RÁPIDA desde la base de datos local (SQLite)
    final localData = await DatabaseService.instance.getAllTransactions();

    // 2. Disparamos la sincronización en SEGUNDO PLANO (No bloquea la UI)
    _syncInBackground();

    // 3. Mostramos la interfaz de inmediato
    return localData;
  }

  Future<void> _syncInBackground() async {
    try {
      await DatabaseService.instance.syncFromFirebase();
      final updatedData = await DatabaseService.instance.getAllTransactions();
      state = AsyncValue.data(
        updatedData,
      ); // Actualiza la UI de forma silenciosa
    } catch (e) {
      print("Error en sincronización de fondo: $e");
    }
  }

  Future<void> addTransaction(Transaction tx) async {
    // 1. Guardar en SQLite
    await DatabaseService.instance.insertTransaction(tx);

    // 2. Actualizar el estado en memoria para que la UI se refresque instantáneamente
    final currentTransactions = state.value ?? [];
    state = AsyncValue.data([tx, ...currentTransactions]);
  }

  Future<void> deleteTransaction(Transaction tx) async {
    // 1. Eliminar de SQLite
    await DatabaseService.instance.deleteTransaction(tx.id);
    // 2. Refrescar estado en memoria
    final currentTransactions = state.value ?? [];
    state = AsyncValue.data(
      currentTransactions.where((t) => t.id != tx.id).toList(),
    );
  }
}

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<Transaction>>(() {
      return TransactionsNotifier();
    });

// Proveedor para calcular matemáticamente el Saldo Actual
final balanceProvider = Provider<double>((ref) {
  final transactionsAsync = ref.watch(transactionsProvider);
  return transactionsAsync.maybeWhen(
    data: (transactions) {
      return transactions.fold(
        0.0,
        (sum, tx) => tx.isIncome ? sum + tx.amount : sum - tx.amount,
      );
    },
    orElse: () => 0.0, // Retorna 0.0 mientras carga o si hay error
  );
});

// Proveedor para filtrar solo los últimos 5 movimientos
final recentTransactionsProvider = Provider<List<Transaction>>((ref) {
  final transactionsAsync = ref.watch(transactionsProvider);
  return transactionsAsync.maybeWhen(
    data: (transactions) {
      final sorted = List<Transaction>.from(transactions)
        ..sort((a, b) => b.date.compareTo(a.date));
      return sorted.take(5).toList();
    },
    orElse: () => [],
  );
});

// Proveedor para el estado de la seguridad Biométrica (Huella/FaceID)
class BiometricsNotifier extends StateNotifier<bool> {
  BiometricsNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('biometrics_enabled') ?? false;
  }

  Future<void> toggle(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometrics_enabled', value);
    state = value;
  }
}

final biometricsProvider = StateNotifierProvider<BiometricsNotifier, bool>((
  ref,
) {
  return BiometricsNotifier();
});
