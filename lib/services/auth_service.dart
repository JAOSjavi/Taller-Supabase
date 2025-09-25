import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Obtener usuario actual
  static User? getCurrentUser() {
    return _supabase.auth.currentUser;
  }

  // Registrarse
  static Future<AuthResponse> signUp(String email, String password) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );
      return response;
    } catch (error) {
      print('Error en signUp: $error');
      rethrow;
    }
  }

  // Iniciar sesión
  static Future<AuthResponse> signIn(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (error) {
      print('Error en signIn: $error');
      rethrow;
    }
  }

  // Cerrar sesión
  static Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Stream de cambios de autenticación
  static Stream<AuthState> get authStateChanges {
    return _supabase.auth.onAuthStateChange;
  }
}
