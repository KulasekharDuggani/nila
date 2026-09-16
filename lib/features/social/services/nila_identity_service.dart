import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class NilaIdentityService {
  static const String _userIdKey = 'nila_user_id';
  static const String _nilaIdKey = 'nila_public_id';

  final Uuid _uuid = const Uuid();

  Future<String> getOrCreateUserId() async {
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

    final existingNilaId = prefs.getString(_nilaIdKey);

    if (existingNilaId != null && existingNilaId.isNotEmpty) {
      return existingNilaId;
    }

    final nilaId = _generateNilaId();

    await prefs.setString(_nilaIdKey, nilaId);

    return nilaId;
  }

  String _generateNilaId() {
    final raw = _uuid.v4().replaceAll('-', '').toUpperCase();

    return 'NILA-${raw.substring(0, 8)}';
  }
}