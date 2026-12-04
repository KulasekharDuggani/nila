import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SecureStorageService {
  static const String _legacyPinHashKey = 'nila_pin_hash';
  static const String _legacyPinOwnerKey = 'nila_pin_hash_owner';

  static const String _assistantNameKey =
      'nila_assistant_name';

  static const String _pronunciationKey =
      'nila_pronunciation';

  static const String _personalityKey =
      'nila_personality';

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  String? _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  String _scopedKey(String baseKey, String? userId) {
    if (userId == null || userId.isEmpty) {
      return baseKey;
    }
    return '${baseKey}_$userId';
  }

  Future<String?> _readPinHash() async {
    final userId = _currentUserId();
    if (userId == null || userId.isEmpty) {
      return _storage.read(key: _legacyPinHashKey);
    }

    final scopedHash = await _storage.read(
      key: _scopedKey(_legacyPinHashKey, userId),
    );
    if (scopedHash != null && scopedHash.isNotEmpty) {
      return scopedHash;
    }

    // Migrate legacy single-user PIN only if not already claimed by another user.
    final legacyHash = await _storage.read(key: _legacyPinHashKey);
    if (legacyHash == null || legacyHash.isEmpty) {
      return null;
    }

    final owner = await _storage.read(key: _legacyPinOwnerKey);
    if (owner == null || owner.isEmpty || owner == userId) {
      await _storage.write(
        key: _scopedKey(_legacyPinHashKey, userId),
        value: legacyHash,
      );
      await _storage.write(key: _legacyPinOwnerKey, value: userId);
      return legacyHash;
    }

    return null;
  }

  String _hashPin(String pin) {
    return sha256
        .convert(utf8.encode(pin))
        .toString();
  }

  Future<void> savePin(String pin) async {
    final hash = _hashPin(pin);
    final userId = _currentUserId();

    await _storage.write(
      key: _scopedKey(_legacyPinHashKey, userId),
      value: hash,
    );
    if (userId != null && userId.isNotEmpty) {
      final owner = await _storage.read(key: _legacyPinOwnerKey);
      if (owner == null || owner.isEmpty) {
        await _storage.write(key: _legacyPinOwnerKey, value: userId);
      }
    }
  }

  Future<bool> verifyPin(String pin) async {
    final storedHash = await _readPinHash();

    if (storedHash == null) {
      return false;
    }

    return storedHash == _hashPin(pin);
  }

  Future<bool> hasPin() async {
    final storedHash = await _readPinHash();

    return storedHash != null &&
        storedHash.isNotEmpty;
  }

  Future<void> deletePin() async {
    final userId = _currentUserId();
    await _storage.delete(
      key: _scopedKey(_legacyPinHashKey, userId),
    );
  }

  Future<void> saveAssistantConfiguration({
    required String assistantName,
    required String pronunciation,
    required String personality,
  }) async {
    final userId = _currentUserId();

    await _storage.write(
      key: _scopedKey(_assistantNameKey, userId),
      value: assistantName,
    );

    await _storage.write(
      key: _scopedKey(_pronunciationKey, userId),
      value: pronunciation,
    );

    await _storage.write(
      key: _scopedKey(_personalityKey, userId),
      value: personality,
    );
  }

  Future<String?> _readScopedOrLegacy(String baseKey) async {
    final userId = _currentUserId();
    if (userId == null || userId.isEmpty) {
      return _storage.read(key: baseKey);
    }

    final scoped = await _storage.read(key: _scopedKey(baseKey, userId));
    if (scoped != null && scoped.isNotEmpty) {
      return scoped;
    }

    final owner = await _storage.read(key: _legacyPinOwnerKey);
    if (owner == null || owner.isEmpty || owner == userId) {
      return _storage.read(key: baseKey);
    }
    return null;
  }

  Future<String?> getAssistantName() async {
    return _readScopedOrLegacy(_assistantNameKey);
  }

  Future<String?> getPronunciation() async {
    return _readScopedOrLegacy(_pronunciationKey);
  }

  Future<String?> getPersonality() async {
    return _readScopedOrLegacy(_personalityKey);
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
    final userId = _currentUserId();
    await _storage.delete(
      key: _scopedKey(_assistantNameKey, userId),
    );

    await _storage.delete(
      key: _scopedKey(_pronunciationKey, userId),
    );

    await _storage.delete(
      key: _scopedKey(_personalityKey, userId),
    );
  }
}