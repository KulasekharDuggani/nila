import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/security/nila_auth_service.dart';

class NilaVoiceSettings {
  final String language;
  final String? voiceName;
  final String? voiceLocale;
  final double speechRate;
  final double pitch;

  const NilaVoiceSettings({
    this.language = 'en-IN',
    this.voiceName,
    this.voiceLocale,
    this.speechRate = 0.45,
    this.pitch = 1,
  });

  NilaVoiceSettings copyWith({
    String? language,
    String? voiceName,
    String? voiceLocale,
    double? speechRate,
    double? pitch,
    bool clearVoice = false,
  }) {
    return NilaVoiceSettings(
      language: language ?? this.language,
      voiceName: clearVoice ? null : (voiceName ?? this.voiceName),
      voiceLocale: clearVoice ? null : (voiceLocale ?? this.voiceLocale),
      speechRate: speechRate ?? this.speechRate,
      pitch: pitch ?? this.pitch,
    );
  }
}

class NilaAiSettings {
  final bool aiEnabled;
  final bool speakResponses;
  final bool includeConversationContext;
  final String responseStyle;

  const NilaAiSettings({
    this.aiEnabled = true,
    this.speakResponses = true,
    this.includeConversationContext = true,
    this.responseStyle = 'balanced',
  });

  NilaAiSettings copyWith({
    bool? aiEnabled,
    bool? speakResponses,
    bool? includeConversationContext,
    String? responseStyle,
  }) {
    return NilaAiSettings(
      aiEnabled: aiEnabled ?? this.aiEnabled,
      speakResponses: speakResponses ?? this.speakResponses,
      includeConversationContext:
          includeConversationContext ?? this.includeConversationContext,
      responseStyle: responseStyle ?? this.responseStyle,
    );
  }
}

class NilaAiUsage {
  final int totalRequests;
  final int todayRequests;
  final DateTime? lastRequestAt;

  const NilaAiUsage({
    required this.totalRequests,
    required this.todayRequests,
    required this.lastRequestAt,
  });
}

class NilaSettingsPreferencesService {
  NilaSettingsPreferencesService._();

  static final NilaSettingsPreferencesService instance =
      NilaSettingsPreferencesService._();

  static const _voiceKey = 'nila_voice_settings_';
  static const _aiKey = 'nila_ai_settings_';
  static const _usageKey = 'nila_ai_usage_';

  String get _scopeKey =>
      NilaAuthService.instance.currentUser?.id ?? 'local_user';

  Future<NilaVoiceSettings> loadVoiceSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_voiceKey$_scopeKey');
    if (raw == null) return const NilaVoiceSettings();

    final json = jsonDecode(raw);
    if (json is! Map<String, dynamic>) return const NilaVoiceSettings();

    return NilaVoiceSettings(
      language: json['language'] as String? ?? 'en-IN',
      voiceName: json['voiceName'] as String?,
      voiceLocale: json['voiceLocale'] as String?,
      speechRate: (json['speechRate'] as num?)?.toDouble() ?? 0.45,
      pitch: (json['pitch'] as num?)?.toDouble() ?? 1,
    );
  }

  Future<void> saveVoiceSettings(NilaVoiceSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_voiceKey$_scopeKey',
      jsonEncode({
        'language': settings.language,
        'voiceName': settings.voiceName,
        'voiceLocale': settings.voiceLocale,
        'speechRate': settings.speechRate,
        'pitch': settings.pitch,
      }),
    );
  }

  Future<NilaAiSettings> loadAiSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_aiKey$_scopeKey');
    if (raw == null) return const NilaAiSettings();

    final json = jsonDecode(raw);
    if (json is! Map<String, dynamic>) return const NilaAiSettings();

    return NilaAiSettings(
      aiEnabled: json['aiEnabled'] as bool? ?? true,
      speakResponses: json['speakResponses'] as bool? ?? true,
      includeConversationContext:
          json['includeConversationContext'] as bool? ?? true,
      responseStyle: json['responseStyle'] as String? ?? 'balanced',
    );
  }

  Future<void> saveAiSettings(NilaAiSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_aiKey$_scopeKey',
      jsonEncode({
        'aiEnabled': settings.aiEnabled,
        'speakResponses': settings.speakResponses,
        'includeConversationContext': settings.includeConversationContext,
        'responseStyle': settings.responseStyle,
      }),
    );
  }

  Future<void> recordAiRequest() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_usageKey$_scopeKey';
    final raw = prefs.getString(key);
    final old = raw == null
        ? <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final todayCount =
        old['date'] == today ? (old['todayRequests'] as int? ?? 0) : 0;

    await prefs.setString(
      key,
      jsonEncode({
        'totalRequests': (old['totalRequests'] as int? ?? 0) + 1,
        'todayRequests': todayCount + 1,
        'date': today,
        'lastRequestAt': now.toIso8601String(),
      }),
    );
  }

  Future<NilaAiUsage> loadAiUsage() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_usageKey$_scopeKey');
    if (raw == null) {
      return const NilaAiUsage(
        totalRequests: 0,
        todayRequests: 0,
        lastRequestAt: null,
      );
    }

    final json = jsonDecode(raw) as Map<String, dynamic>;
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';

    return NilaAiUsage(
      totalRequests: json['totalRequests'] as int? ?? 0,
      todayRequests: json['date'] == today
          ? json['todayRequests'] as int? ?? 0
          : 0,
      lastRequestAt: json['lastRequestAt'] is String
          ? DateTime.tryParse(json['lastRequestAt'] as String)
          : null,
    );
  }

  Future<void> clearAiUsage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_usageKey$_scopeKey');
  }
}
