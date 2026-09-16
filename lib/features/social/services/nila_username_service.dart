import 'package:shared_preferences/shared_preferences.dart';

class NilaUsernameService {
  static const String _usernameKey = 'nila_username';

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_usernameKey);
  }

  Future<void> saveUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _usernameKey,
      username.trim(),
    );
  }

  Future<void> clearUsername() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_usernameKey);
  }
}