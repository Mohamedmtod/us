import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/status_model.dart';

/// Local offline cache for user & partner statuses (`shared_preferences`).
class LocalStatusStorage {
  static const _myStatusPrefix = 'between_us_my_status_';
  static const _partnerStatusPrefix = 'between_us_partner_status_';
  static const _pendingSyncPrefix = 'between_us_pending_sync_';

  Future<void> saveMyStatus(UserStatus status, {required bool pendingSync}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_myStatusPrefix${status.userId}',
      jsonEncode(status.toJson()),
    );
    await prefs.setBool('$_pendingSyncPrefix${status.userId}', pendingSync);
  }

  Future<UserStatus?> loadMyStatus(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_myStatusPrefix$userId');
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserStatus.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasPendingSync(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_pendingSyncPrefix$userId') ?? false;
  }

  Future<void> clearPendingSync(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_pendingSyncPrefix$userId', false);
  }

  Future<void> savePartnerStatus(UserStatus status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_partnerStatusPrefix${status.coupleId}',
      jsonEncode(status.toJson()),
    );
  }

  Future<UserStatus?> loadPartnerStatus(String coupleId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_partnerStatusPrefix$coupleId');
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserStatus.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
