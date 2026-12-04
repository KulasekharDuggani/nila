import 'package:shared_preferences/shared_preferences.dart';

enum NilaAvatarGender {
  female,
  male,
  neutral,
}

class NilaProfilePreferences {
  final NilaAvatarGender gender;
  final String? avatarUrl;
  final String? fullName;
  final String? phone;
  final DateTime? dateOfBirth;
  final String? location;
  final String? bio;

  const NilaProfilePreferences({
    this.gender = NilaAvatarGender.neutral,
    this.avatarUrl,
    this.fullName,
    this.phone,
    this.dateOfBirth,
    this.location,
    this.bio,
  });

  NilaProfilePreferences copyWith({
    NilaAvatarGender? gender,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    String? fullName,
    String? phone,
    DateTime? dateOfBirth,
    bool clearDateOfBirth = false,
    String? location,
    String? bio,
  }) {
    return NilaProfilePreferences(
      gender: gender ?? this.gender,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      dateOfBirth:
          clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
      location: location ?? this.location,
      bio: bio ?? this.bio,
    );
  }
}

/// Stores per-account profile display and personal detail preferences.
class NilaProfilePreferencesService {
  NilaProfilePreferencesService._();

  static final NilaProfilePreferencesService instance =
      NilaProfilePreferencesService._();

  static const String _genderPrefix = 'nila_profile_gender_';
  static const String _avatarUrlPrefix = 'nila_profile_avatar_url_';
  static const String _fullNamePrefix = 'nila_profile_full_name_';
  static const String _phonePrefix = 'nila_profile_phone_';
  static const String _dobPrefix = 'nila_profile_dob_';
  static const String _locationPrefix = 'nila_profile_location_';
  static const String _bioPrefix = 'nila_profile_bio_';

  String? _cleanOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<NilaProfilePreferences> load(String scopeKey) async {
    final prefs = await SharedPreferences.getInstance();
    final rawGender = prefs.getString('$_genderPrefix$scopeKey');
    final rawDob = prefs.getString('$_dobPrefix$scopeKey');

    final gender = switch (rawGender) {
      'female' => NilaAvatarGender.female,
      'male' => NilaAvatarGender.male,
      _ => NilaAvatarGender.neutral,
    };

    return NilaProfilePreferences(
      gender: gender,
      avatarUrl: _cleanOptional(prefs.getString('$_avatarUrlPrefix$scopeKey')),
      fullName: _cleanOptional(prefs.getString('$_fullNamePrefix$scopeKey')),
      phone: _cleanOptional(prefs.getString('$_phonePrefix$scopeKey')),
      dateOfBirth: rawDob != null ? DateTime.tryParse(rawDob) : null,
      location: _cleanOptional(prefs.getString('$_locationPrefix$scopeKey')),
      bio: _cleanOptional(prefs.getString('$_bioPrefix$scopeKey')),
    );
  }

  Future<void> _writeOptional(
    SharedPreferences prefs,
    String key,
    String? value,
  ) async {
    final cleaned = _cleanOptional(value);
    if (cleaned == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, cleaned);
    }
  }

  Future<void> saveGender(String scopeKey, NilaAvatarGender gender) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_genderPrefix$scopeKey', gender.name);
  }

  Future<void> saveAvatarUrl(String scopeKey, String? url) async {
    final prefs = await SharedPreferences.getInstance();
    await _writeOptional(prefs, '$_avatarUrlPrefix$scopeKey', url);
  }

  Future<void> saveAll(String scopeKey, NilaProfilePreferences value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_genderPrefix$scopeKey', value.gender.name);
    await _writeOptional(prefs, '$_avatarUrlPrefix$scopeKey', value.avatarUrl);
    await _writeOptional(prefs, '$_fullNamePrefix$scopeKey', value.fullName);
    await _writeOptional(prefs, '$_phonePrefix$scopeKey', value.phone);
    await _writeOptional(prefs, '$_locationPrefix$scopeKey', value.location);
    await _writeOptional(prefs, '$_bioPrefix$scopeKey', value.bio);

    final dobKey = '$_dobPrefix$scopeKey';
    if (value.dateOfBirth == null) {
      await prefs.remove(dobKey);
    } else {
      await prefs.setString(dobKey, value.dateOfBirth!.toIso8601String());
    }
  }
}
