import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../services/database_service.dart';

class AuthNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    return null; // Inicialmente el usuario no está logueado
  }

  Future<bool> login(String username, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await DatabaseService.instance.loginUser(username, password);
      if (user != null) {
        state = AsyncValue.data(user);
        return true;
      } else {
        state = const AsyncValue.data(null);
        return false;
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> register(String username, String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final exists = await DatabaseService.instance.checkUserExists(username);
      if (exists) {
        state = const AsyncValue.data(null);
        return false; // El usuario ya existe
      }
      final user = await DatabaseService.instance.registerUser(
        username,
        email,
        password,
      );
      state = AsyncValue.data(user);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(() {
  return AuthNotifier();
});
