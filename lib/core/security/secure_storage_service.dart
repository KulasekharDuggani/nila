import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const String _pinHashKey = 'nila_pin_hash';

  static const String _assistantNameKey =
      'nila_assistant_name';

  static const String _pronunciationKey =
      'nila_pronunciation';

  static const String _personalityKey =
      'nila_personality';

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  String _hashPin(String pin) {
    return sha256
        .convert(utf8.encode(pin))
        .toString();
  }

  Future<void> savePin(String pin) async {
    final hash = _hashPin(pin);

    await _storage.write(
      key: _pinHashKey,
      value: hash,
    );
  }

  Future<bool> verifyPin(String pin) async {
    final storedHash = await _storage.read(
      key: _pinHashKey,
    );

    if (storedHash == null) {
      return false;
    }

    return storedHash == _hashPin(pin);
  }

  Future<bool> hasPin() async {
    final storedHash = await _storage.read(
      key: _pinHashKey,
    );

    return storedHash != null &&
        storedHash.isNotEmpty;
  }

  Future<void> deletePin() async {
    await _storage.delete(
      key: _pinHashKey,
    );
  }

  Future<void> saveAssistantConfiguration({
    required String assistantName,
    required String pronunciation,
    required String personality,
  }) async {
    await _storage.write(
      key: _assistantNameKey,
      value: assistantName,
    );

    await _storage.write(
      key: _pronunciationKey,
      value: pronunciation,
    );

    await _storage.write(
      key: _personalityKey,
      value: personality,
    );
  }

  Future<String?> getAssistantName() async {
    return _storage.read(
      key: _assistantNameKey,
    );
  }

  Future<String?> getPronunciation() async {
    return _storage.read(
      key: _pronunciationKey,
    );
  }

  Future<String?> getPersonality() async {
    return _storage.read(
      key: _personalityKey,
    );
  }

  Future<bool> hasAssistantConfiguration() async {
    final name = await getAssistantName();
    final pronunciation = await getPronunciation();
    final personality = await getPersonality();

    return name != null &&
        name.isNotEmpty &&
        pronunciation != null &&
        pronunciation.isNotEmpty &&
        personality != null &&
        personality.isNotEmpty;
  }

  Future<void> deleteAssistantConfiguration() async {
    await _storage.delete(
      key: _assistantNameKey,
    );

    await _storage.delete(
      key: _pronunciationKey,
    );

    await _storage.delete(
      key: _personalityKey,
    );
  }
}