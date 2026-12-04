import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricLinkedAccount {
  final String userId;
  final String email;
  final String password;

  const BiometricLinkedAccount({
    required this.userId,
    required this.email,
    required this.password,
  });

  /// Returns a masked version of the email for privacy when displayed to
  /// another user on the same device.
  String get maskedEmail {
    final parts = email.split('@');
    if (parts.length != 2 || parts[0].isEmpty) {
      return 'another account';
    }
    final local = parts[0];
    final prefix = local.length <= 2 ? local[0] : local.substring(0, 2);
    return '$prefix***@${parts[1]}';
  }
}

/// Persists an account-bound biometric login credential in secure storage so
/// fingerprint login on this device only unlocks the specific enrolled account.
class BiometricAccountService {
  BiometricAccountService._();

  static final BiometricAccountService instance = BiometricAccountService._();

  static const String _userIdKey = 'nila_biometric_user_id';
  static const String _emailKey = 'nila_biometric_email';
  static const String _passwordKey = 'nila_biometric_password';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<BiometricLinkedAccount?> getLinkedAccount() async {
    final userId = await _storage.read(key: _userIdKey);
    final email = await _storage.read(key: _emailKey);
    final password = await _storage.read(key: _passwordKey);

    if (userId == null ||
        userId.isEmpty ||
        email == null ||
        email.isEmpty ||
        password == null ||
        password.isEmpty) {
      return null;
    }

    return BiometricLinkedAccount(
      userId: userId,
      email: email,
      password: password,
    );
  }

  Future<bool> isLinkedToUser(String userId) async {
    final linked = await getLinkedAccount();
    return linked != null && linked.userId == userId;
  }

  Future<bool> isLinkedToDifferentUser(String userId) async {
    final linked = await getLinkedAccount();
    return linked != null && linked.userId != userId;
  }

  /// Links biometric login on this device to [userId].
  /// Throws [StateError] if biometric login is already bound to a different account.
  Future<void> linkAccount({
    required String userId,
    required String email,
    required String password,
  }) async {
    final existing = await getLinkedAccount();
    if (existing != null && existing.userId != userId) {
      throw StateError(
        'Biometric login on this device is already linked to ${existing.maskedEmail}.',
      );
    }

    await _storage.write(key: _userIdKey, value: userId);
    await _storage.write(key: _emailKey, value: email.trim());
    await _storage.write(key: _passwordKey, value: password);
  }

  /// Unlinks biometric login only if it belongs to [userId].
  Future<void> unlinkAccount({required String userId}) async {
    final existing = await getLinkedAccount();
    if (existing == null || existing.userId != userId) {
      return;
    }

    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _passwordKey);
  }
}
