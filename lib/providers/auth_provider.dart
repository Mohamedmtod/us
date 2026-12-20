import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/profile_repository.dart';
import 'supabase_provider.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseClientProvider)),
);

/// Matches `CONTRACTS.md` section 5 `authProvider` shape.
class AuthNotifier extends StateNotifier<User?> {
  AuthNotifier(this._repo) : super(_repo.currentUser) {
    _sub = _repo.onAuthStateChange.listen((authState) {
      state = authState.session?.user;
    });
  }

  final AuthRepository _repo;
  late final StreamSubscription<AuthState> _sub;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    final res = await _repo.signUp(email: email, password: password);
    state = res.session?.user;
    return res;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final res = await _repo.signIn(email: email, password: password);
    state = res.session?.user ?? res.user;
    return res;
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = null;
  }

  Future<void> resetPasswordForEmail(String email) async {
    await _repo.resetPasswordForEmail(email);
  }

  Future<void> updatePassword(String newPassword) async {
    await _repo.updatePassword(newPassword);
  }

  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    state = null;
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, User?>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);

final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authProvider)?.id,
);

final currentProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final user = ref.watch(authProvider);
  if (user == null) return null;
  return ref.watch(profileRepositoryProvider).fetchProfile(user.id);
});
