import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/couple_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/couple_repository.dart';
import 'auth_provider.dart';
import 'supabase_provider.dart';

final coupleRepositoryProvider = Provider<CoupleRepository>(
  (ref) => CoupleRepository(ref.watch(supabaseClientProvider)),
);

/// Matches `CONTRACTS.md` section 5 `currentCoupleProvider`.
final currentCoupleProvider = FutureProvider<Couple?>((ref) async {
  final user = ref.watch(authProvider);
  if (user == null) return null;
  return ref.watch(coupleRepositoryProvider).fetchCurrentCouple();
});

final partnerProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final user = ref.watch(authProvider);
  final couple = await ref.watch(currentCoupleProvider.future);
  if (user == null || couple == null) return null;
  final partnerId = couple.partnerIdFor(user.id);
  if (partnerId == null) return null;
  return ref.watch(profileRepositoryProvider).fetchProfile(partnerId);
});
