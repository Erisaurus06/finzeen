import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/user.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_database/firebase_database.dart' hide Transaction;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finzeen.db');
    return _database!;
  }

  // Obtener instancia de Firebase RTDB de forma segura con la URL del .env
  FirebaseDatabase get _rtdb {
    final dbUrl = dotenv.env['FIREBASE_DATABASE_URL'];
    if (dbUrl != null && dbUrl.isNotEmpty) {
      return FirebaseDatabase.instanceFor(
        app: firebase_auth.FirebaseAuth.instance.app,
        databaseURL: dbUrl,
      );
    }
    return FirebaseDatabase.instance;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Incrementar el versionamiento (ej. version: 2) si después cambias la estructura
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE users (
      id TEXT PRIMARY KEY,
      username TEXT NOT NULL UNIQUE,
      email TEXT NOT NULL,
      password TEXT NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE transactions (
      id TEXT PRIMARY KEY,
      amount REAL NOT NULL,
      description TEXT NOT NULL,
      date TEXT NOT NULL,
      isIncome INTEGER NOT NULL,
      category TEXT NOT NULL
    )
    ''');
  }

  Future<void> insertTransaction(Transaction transaction) async {
    final db = await instance.database;
    await db.insert(
      'transactions',
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // -- SINCRONIZACIÓN EN LA NUBE (FIREBASE RTDB) --
    try {
      final user = firebase_auth.FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _rtdb
            .ref('users/${user.uid}/transactions/${transaction.id}')
            .set(transaction.toMap());
      }
    } catch (e) {
      print("Error guardando en Firebase: $e");
    }
  }

  Future<List<Transaction>> getAllTransactions() async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map((json) => Transaction.fromMap(json)).toList();
  }

  Future<void> deleteTransaction(String id) async {
    final db = await instance.database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);

    // -- SINCRONIZACIÓN EN LA NUBE (FIREBASE RTDB) --
    try {
      final user = firebase_auth.FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _rtdb.ref('users/${user.uid}/transactions/$id').remove();
      }
    } catch (e) {
      print("Error borrando en Firebase: $e");
    }
  }

  // -- MÉTODO PARA RESTAURAR DATOS DESDE LA NUBE --
  Future<void> syncFromFirebase() async {
    try {
      final user = firebase_auth.FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final snapshot = await _rtdb.ref('users/${user.uid}/transactions').get();

      if (snapshot.exists && snapshot.value != null) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final db = await instance.database;

        Batch batch = db.batch();
        batch.delete(
          'transactions',
        ); // Limpiamos tabla para evitar mezclar cuentas de usuarios distintos
        data.forEach((key, value) {
          final txMap = Map<String, dynamic>.from(value as Map);
          batch.insert(
            'transactions',
            txMap,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        });
        await batch.commit(noResult: true); // Ejecuta todo en bloque optimizado
      }
    } catch (e) {
      print("Error sincronizando desde Firebase: $e");
    }
  }

  // -- MÉTODO PARA LIMPIAR DATOS LOCALES AL CERRAR SESIÓN --
  Future<void> clearLocalData() async {
    final db = await instance.database;
    await db.delete('transactions'); // Borra caché local por seguridad
  }

  // --- MÉTODOS DE AUTENTICACIÓN ---

  Future<bool> checkUserExists(String username) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty;
  }

  Future<User?> loginUser(String username, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<User> registerUser(
    String username,
    String email,
    String password,
  ) async {
    final db = await instance.database;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    // Nota: En producción, la contraseña siempre debería guardarse con Hash (ej. paquete crypto)
    final userMap = {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
    };
    await db.insert('users', userMap);
    return User(id: id, username: username, email: email);
  }
}
