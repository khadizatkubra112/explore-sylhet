import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static final supabase = Supabase.instance.client;

  // REGISTRATION
  static Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return await supabase.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': fullName.trim()},
    );
  }

  // LOGIN
  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await supabase.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  // FORGOT PASSWORD
  static Future<void> resetPassword(String email) async {
    await supabase.auth.resetPasswordForEmail(email.trim());
  }

  // LOGOUT
  static Future<void> logout() async {
    await supabase.auth.signOut();
  }
}
