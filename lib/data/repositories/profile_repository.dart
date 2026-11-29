import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/exceptions.dart';
import '../models/user_model.dart';

class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<UserProfile?> fetchProfile(String userId) async {
    try {
      final row = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      return UserProfile.fromJson(row);
    } on PostgrestException catch (e) {
      throw RLSException(e.message);
    }
  }

  Future<UserProfile> upsertProfile(UserProfile profile) async {
    try {
      final row = await _client
          .from('profiles')
          .upsert(profile.toUpsertJson())
          .select()
          .single();
      return UserProfile.fromJson(row);
    } on PostgrestException catch (e) {
      throw RLSException(e.message);
    }
  }
}
