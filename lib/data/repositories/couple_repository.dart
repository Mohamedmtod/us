import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/exceptions.dart';
import '../models/couple_model.dart';

class CoupleRepository {
  CoupleRepository(this._client);

  final SupabaseClient _client;

  Future<Couple?> fetchCurrentCouple() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    try {
      final row = await _client
          .from('couples')
          .select()
          .or('member_one.eq.${user.id},member_two.eq.${user.id}')
          .maybeSingle();
      if (row == null) return null;
      return Couple.fromJson(row);
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<Couple> createCouple({String? welcomeMessage}) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw CoupleException('Not signed in');
    }

    try {
      await _client.rpc(
        'create_couple',
        params: {
          'member_one_id': user.id,
          'welcome_message': welcomeMessage,
        },
      );
      final created = await fetchCurrentCouple();
      if (created == null) {
        throw CoupleException('Couple created but could not be loaded');
      }
      return created;
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<String> generateInviteCode(String coupleId) async {
    try {
      final result = await _client.rpc(
        'generate_invite_code',
        params: {'couple_id': coupleId},
      );
      return result as String;
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<Couple> redeemInviteCode(String inviteCode) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw CoupleException('Not signed in');
    }

    try {
      await _client.rpc(
        'redeem_invite_code',
        params: {
          'invite_code': inviteCode.trim().toUpperCase(),
          'member_two_id': user.id,
        },
      );
      final joined = await fetchCurrentCouple();
      if (joined == null) {
        throw CoupleException('Joined couple but could not load it');
      }
      return joined;
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<void> unpairCouple(String coupleId) async {
    try {
      await _client.rpc(
        'unpair_couple',
        params: {'couple_id': coupleId},
      );
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }

  Future<DateTime> markWelcomeSeen(String coupleId) async {
    try {
      final res = await _client.rpc(
        'mark_welcome_seen',
        params: {'couple_id': coupleId},
      );
      return DateTime.parse(res as String).toUtc();
    } on PostgrestException catch (e) {
      throw CoupleException(e.message);
    }
  }
}
