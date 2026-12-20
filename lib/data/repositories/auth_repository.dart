import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/exceptions.dart';

class AuthRepository {
  AuthRepository(this._client);

  static const String _mobileRedirectUrl = 'betweenus://login-callback';

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: kIsWeb ? null : _mobileRedirectUrl,
      );
    } on AuthException catch (e) {
      throw AuthFailureException(e.message);
    }
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw AuthFailureException(e.message);
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resetPasswordForEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: kIsWeb ? null : _mobileRedirectUrl,
      );
    } on AuthException catch (e) {
      throw AuthFailureException(e.message);
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      throw AuthFailureException(e.message);
    }
  }

  Future<void> deleteAccount() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw AuthFailureException('No active user session');
    }
    try {
      await _client.rpc(
        'delete_user_account',
        params: {'user_id': user.id},
      );
      try {
        await _client.auth.signOut(scope: SignOutScope.local);
      } catch (_) {
        // User row is already deleted server-side; ignore sign-out errors.
      }
    } on PostgrestException catch (e) {
      throw AuthFailureException(e.message);
    }
  }
}
