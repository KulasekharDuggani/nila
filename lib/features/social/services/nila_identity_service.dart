import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class NilaIdentityService {
  static const String _userIdKey = 'nila_user_id';
  static const String _nilaIdKey = 'nila_public_id';

  final Uuid _uuid = const Uuid();

  String? _currentAuthUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  String _scopedKey(String baseKey) {
    final authUserId = _currentAuthUserId();
    if (authUserId == null || authUserId.isEmpty) {
      return baseKey;
    }
    return '${baseKey}_$authUserId';
  }

  Future<String> getOrCreateUserId() async {
    final authUserId = _currentAuthUserId();
    if (authUserId != null && authUserId.isNotEmpty) {
      return authUserId;
    }

    final prefs = await SharedPreferences.getInstance();
    final existingId = prefs.getString(_userIdKey);

    if (existingId != null && existingId.isNotEmpty) {
      return existingId;
    }

    final userId = _uuid.v4();
    await prefs.setString(_userIdKey, userId);
    return userId;
  }

  Future<String> getOrCreateNilaId() async {
    final prefs = await SharedPreferences.getInstance();
    final key = _scopedKey(_nilaIdKey);

    final existingNilaId = prefs.getString(key);

    if (existingNilaId != null && existingNilaId.isNotEmpty) {
      return existingNilaId;
    }

    final nilaId = _generateNilaId();

    await prefs.setString(key, nilaId);

    return nilaId;
  }

  Future<void> saveNilaId(String nilaId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scopedKey(_nilaIdKey), nilaId);
  }

  String _generateNilaId() {
    final raw = _uuid.v4().replaceAll('-', '').toUpperCase();

    return 'NILA-${raw.substring(0, 8)}';
  }
}