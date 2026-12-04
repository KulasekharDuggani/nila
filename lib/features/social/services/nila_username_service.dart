import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NilaUsernameService {
  static const String _usernameKey = 'nila_username';

  String _scopedKey() {
    try {
      final authUserId = Supabase.instance.client.auth.currentUser?.id;
      if (authUserId != null && authUserId.isNotEmpty) {
        return '${_usernameKey}_$authUserId';
      }
    } catch (_) {
      // Fallback to global key when Supabase isn't initialized (e.g. tests).
    }
    return _usernameKey;
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_scopedKey());
  }

  Future<void> saveUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _scopedKey(),
      username.trim(),
    );
  }

  Future<void> clearUsername() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_scopedKey());
  }
}