import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';

import '../../app/theme/nila_appearance_service.dart';
import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'services/nila_settings_preferences_service.dart';

enum SettingsDetail {
  voice,
  aiAssistant,
  aiPreferences,
  aiUsage,
  location,
  appearance,
  about,
}

class SettingsDetailScreen extends StatefulWidget {
  final SettingsDetail detail;

  const SettingsDetailScreen({super.key, required this.detail});

  @override
  State<SettingsDetailScreen> createState() => _SettingsDetailScreenState();
}

class _SettingsDetailScreenState extends State<SettingsDetailScreen> {
  final NilaSettingsPreferencesService _preferences =
      NilaSettingsPreferencesService.instance;
  final FlutterTts _tts = FlutterTts();

  NilaVoiceSettings _voice = const NilaVoiceSettings();
  NilaAiSettings _ai = const NilaAiSettings();
  NilaAiUsage _usage = const NilaAiUsage(
    totalRequests: 0,
    todayRequests: 0,
    lastRequestAt: null,
  );
  NilaThemeMode _themeMode = NilaThemeMode.dark;
  List<String> _languages = const ['en-IN', 'en-US', 'en-GB'];
  List<_VoiceChoice> _voices = const [];
  bool _isLoading = true;
  bool _locationEnabled = false;
  LocationPermission _locationPermission = LocationPermission.denied;
  String? _error;
  String? _voiceError;

  String get _title => switch (widget.detail) {
    SettingsDetail.voice => 'Voice',
    SettingsDetail.aiAssistant => 'AI Assistant',
    SettingsDetail.aiPreferences => 'AI Preferences',
    SettingsDetail.aiUsage => 'AI Usage',
    SettingsDetail.location => 'Location',
    SettingsDetail.appearance => 'Appearance',
    SettingsDetail.about => 'About NILA',
  };

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final voice = await _preferences.loadVoiceSettings();
      final ai = await _preferences.loadAiSettings();
      final usage = await _preferences.loadAiUsage();
      final themeMode = NilaAppearanceService.instance.mode.value;
      if (!_languages.contains(voice.language)) {
        _languages = [..._languages, voice.language];
      }

      if (widget.detail == SettingsDetail.voice) {
        await _loadVoiceOptions();
      } else if (widget.detail == SettingsDetail.location) {
        await _loadLocationStatus();
      }

      if (!mounted) return;
      setState(() {
        _voice = voice;
        _ai = ai;
        _usage = usage;
        _themeMode = themeMode;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Could not load settings: $error';
      });
    }
  }

  Future<void> _loadVoiceOptions() async {
    try {
      final languageResult = await _tts.getLanguages;
      final languages = languageResult is Iterable
          ? languageResult.whereType<String>().toSet().toList()
          : <String>[];
      final voiceResult = await _tts.getVoices;
      final voices = <_VoiceChoice>[];
      if (voiceResult is Iterable) {
        for (final voice in voiceResult) {
          if (voice is! Map) continue;
          final name = voice['name']?.toString().trim() ?? '';
          final locale = voice['locale']?.toString().trim() ?? '';
          if (name.isNotEmpty && locale.isNotEmpty) {
            voices.add(_VoiceChoice(name: name, locale: locale));
          }
        }
      }
      if (languages.isNotEmpty) {
        _languages = languages;
      }
      _voices = voices;
    } catch (error) {
      _voiceError = 'Could not load device voices: $error';
    }
  }

  Future<void> _loadLocationStatus() async {
    _locationEnabled = await Geolocator.isLocationServiceEnabled();
    _locationPermission = await Geolocator.checkPermission();
  }

  Future<void> _saveVoice(NilaVoiceSettings value) async {
    try {
      await _preferences.saveVoiceSettings(value);
      if (mounted) setState(() => _voice = value);
    } catch (error) {
      _showError('Could not save voice settings: $error');
    }
  }

  Future<void> _saveAi(NilaAiSettings value) async {
    try {
      await _preferences.saveAiSettings(value);
      if (mounted) setState(() => _ai = value);
    } catch (error) {
      _showError('Could not save AI settings: $error');
    }
  }

  Future<void> _saveThemeMode(NilaThemeMode value) async {
    try {
      await NilaAppearanceService.instance.setMode(value);
      if (mounted) setState(() => _themeMode = value);
    } catch (error) {
      _showError('Could not save appearance: $error');
    }
  }

  Future<void> _requestLocationPermission() async {
    try {
      if (!_locationEnabled) {
        await Geolocator.openLocationSettings();
      } else if (_locationPermission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
      } else {
        if (_locationPermission == LocationPermission.denied) {
          _locationPermission = await Geolocator.requestPermission();
        }
      }
      _locationEnabled = await Geolocator.isLocationServiceEnabled();
      _locationPermission = await Geolocator.checkPermission();
      if (mounted) setState(() {});
    } catch (error) {
      _showError('Could not check location permission: $error');
    }
  }

  Future<void> _clearUsage() async {
    try {
      await _preferences.clearAiUsage();
      if (mounted) {
        setState(() {
          _usage = const NilaAiUsage(
            totalRequests: 0,
            todayRequests: 0,
            lastRequestAt: null,
          );
        });
      }
    } catch (error) {
      _showError('Could not clear usage history: $error');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _permissionLabel() => switch (_locationPermission) {
    LocationPermission.denied => 'Not granted',
    LocationPermission.deniedForever => 'Blocked in device settings',
    LocationPermission.whileInUse => 'Allowed while using NILA',
    LocationPermission.always => 'Allowed',
    LocationPermission.unableToDetermine => 'Unable to determine',
  };

  Widget _sectionCard({required List<Widget> children}) {
    return Material(
      color: NilaColors.surface,
      borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(NilaSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget _description(String text) => Padding(
    padding: const EdgeInsets.only(bottom: NilaSpacing.md),
    child: Text(text, style: NilaTextStyles.body),
  );

  Widget _buildVoiceSettings() {
    final currentLanguage = _languages.contains(_voice.language)
        ? _voice.language
        : null;
    final voiceIndex = _voices.indexWhere(
      (voice) =>
          voice.name == _voice.voiceName && voice.locale == _voice.voiceLocale,
    );
    final currentVoice = voiceIndex == -1 ? null : _voices[voiceIndex];

    return _sectionCard(
      children: [
        _description(
          'Choose how NILA speaks responses. Available languages and voices '
          'depend on the speech engines installed on this device.',
        ),
        DropdownButtonFormField<String>(
          initialValue: currentLanguage,
          decoration: const InputDecoration(labelText: 'Language'),
          items: _languages
              .map(
                (language) =>
                    DropdownMenuItem(value: language, child: Text(language)),
              )
              .toList(),
          onChanged: (language) {
            if (language != null) {
              _saveVoice(_voice.copyWith(language: language));
            }
          },
        ),
        const SizedBox(height: NilaSpacing.md),
        DropdownButtonFormField<_VoiceChoice?>(
          initialValue: currentVoice,
          decoration: const InputDecoration(labelText: 'Voice'),
          items: [
            const DropdownMenuItem<_VoiceChoice?>(
              value: null,
              child: Text('System default'),
            ),
            ..._voices.map(
              (voice) => DropdownMenuItem<_VoiceChoice?>(
                value: voice,
                child: Text('${voice.name} (${voice.locale})'),
              ),
            ),
          ],
          onChanged: (voice) => _saveVoice(
            _voice.copyWith(
              voiceName: voice?.name,
              voiceLocale: voice?.locale,
              clearVoice: voice == null,
            ),
          ),
        ),
        if (_voiceError != null) ...[
          const SizedBox(height: NilaSpacing.sm),
          Text(_voiceError!, style: NilaTextStyles.caption),
        ],
        const SizedBox(height: NilaSpacing.md),
        Text('Speaking rate: ${_voice.speechRate.toStringAsFixed(2)}'),
        Slider(
          value: _voice.speechRate.clamp(0.25, 1.0),
          min: 0.25,
          max: 1,
          divisions: 15,
          onChanged: (value) =>
              setState(() => _voice = _voice.copyWith(speechRate: value)),
          onChangeEnd: (value) =>
              _saveVoice(_voice.copyWith(speechRate: value)),
        ),
        Text('Pitch: ${_voice.pitch.toStringAsFixed(2)}'),
        Slider(
          value: _voice.pitch.clamp(0.5, 2.0),
          min: 0.5,
          max: 2,
          divisions: 15,
          onChanged: (value) =>
              setState(() => _voice = _voice.copyWith(pitch: value)),
          onChangeEnd: (value) => _saveVoice(_voice.copyWith(pitch: value)),
        ),
      ],
    );
  }

  Widget _buildAiAssistantSettings() => _sectionCard(
    children: [
      _description(
        'Control NILA AI responses and speech. Local assistant commands '
        'continue to work when AI responses are turned off.',
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Enable AI responses'),
        subtitle: const Text('Allow requests to the NILA AI service'),
        value: _ai.aiEnabled,
        onChanged: (value) => _saveAi(_ai.copyWith(aiEnabled: value)),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Speak responses aloud'),
        value: _ai.speakResponses,
        onChanged: (value) => _saveAi(_ai.copyWith(speakResponses: value)),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Use recent conversation context'),
        subtitle: const Text(
          'Send recent messages with AI requests for continuity',
        ),
        value: _ai.includeConversationContext,
        onChanged: (value) =>
            _saveAi(_ai.copyWith(includeConversationContext: value)),
      ),
      const Divider(),
      Text('Service', style: NilaTextStyles.sectionTitle),
      const SizedBox(height: NilaSpacing.xs),
      Text(
        'NILA AI service is configured in this app. Connection is checked '
        'when you send a request.',
        style: NilaTextStyles.body,
      ),
    ],
  );

  Widget _buildAiPreferences() => _sectionCard(
    children: [
      _description('Set the default level of detail for NILA AI responses.'),
      RadioGroup<String>(
        groupValue: _ai.responseStyle,
        onChanged: (value) {
          if (value != null) {
            _saveAi(_ai.copyWith(responseStyle: value));
          }
        },
        child: Column(
          children: [
            for (final option in const [
              ('concise', 'Concise', 'Short, direct answers'),
              ('balanced', 'Balanced', 'A practical level of detail'),
              ('detailed', 'Detailed', 'More explanation and context'),
            ])
              RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                title: Text(option.$2),
                subtitle: Text(option.$3),
                value: option.$1,
              ),
          ],
        ),
      ),
    ],
  );

  Widget _buildAiUsage() => _sectionCard(
    children: [
      _description(
        'Request totals are stored on this device for your account. '
        'They do not include backend token or billing metrics.',
      ),
      _usageRow('Requests today', '${_usage.todayRequests}'),
      _usageRow('Total requests', '${_usage.totalRequests}'),
      _usageRow(
        'Last request',
        _usage.lastRequestAt?.toLocal().toString() ?? 'No requests yet',
      ),
      const SizedBox(height: NilaSpacing.md),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: _usage.totalRequests == 0 ? null : _clearUsage,
          child: const Text('Clear usage history'),
        ),
      ),
    ],
  );

  Widget _usageRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NilaSpacing.sm),
    child: Row(
      children: [
        Expanded(child: Text(label, style: NilaTextStyles.body)),
        Flexible(
          child: Text(
            value,
            style: NilaTextStyles.sectionTitle,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    ),
  );

  Widget _buildLocation() => _sectionCard(
    children: [
      _description(
        'NILA only checks your foreground location permission here. '
        'It does not read or share your coordinates.',
      ),
      _usageRow('Location services', _locationEnabled ? 'On' : 'Off'),
      _usageRow('Permission', _permissionLabel()),
      Align(
        alignment: Alignment.centerRight,
        child: FilledButton(
          onPressed: _requestLocationPermission,
          child: Text(
            !_locationEnabled
                ? 'Open location settings'
                : _locationPermission == LocationPermission.deniedForever
                ? 'Open app settings'
                : _locationPermission == LocationPermission.denied
                ? 'Request permission'
                : 'Refresh status',
          ),
        ),
      ),
    ],
  );

  Widget _buildAppearance() => _sectionCard(
    children: [
      _description('Choose the color theme used throughout NILA.'),
      RadioGroup<NilaThemeMode>(
        groupValue: _themeMode,
        onChanged: (value) {
          if (value != null) _saveThemeMode(value);
        },
        child: Column(
          children: [
            for (final option in NilaThemeMode.values)
              RadioListTile<NilaThemeMode>(
                contentPadding: EdgeInsets.zero,
                title: Text(switch (option) {
                  NilaThemeMode.dark => 'Dark',
                  NilaThemeMode.light => 'Light',
                  NilaThemeMode.system => 'Follow device setting',
                }),
                value: option,
              ),
          ],
        ),
      ),
    ],
  );

  Widget _buildAbout() => _sectionCard(
    children: [
      Text('NILA', style: NilaTextStyles.appTitle),
      const SizedBox(height: NilaSpacing.sm),
      Text('Version 1.0.0', style: NilaTextStyles.body),
      const SizedBox(height: NilaSpacing.md),
      Text(
        'A private space for your assistant, memories, dreams, and '
        'connections.',
        style: NilaTextStyles.body,
      ),
    ],
  );

  Widget _buildContent() => switch (widget.detail) {
    SettingsDetail.voice => _buildVoiceSettings(),
    SettingsDetail.aiAssistant => _buildAiAssistantSettings(),
    SettingsDetail.aiPreferences => _buildAiPreferences(),
    SettingsDetail.aiUsage => _buildAiUsage(),
    SettingsDetail.location => _buildLocation(),
    SettingsDetail.appearance => _buildAppearance(),
    SettingsDetail.about => _buildAbout(),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(title: Text(_title)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(NilaSpacing.lg),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(NilaSpacing.lg),
              children: [_buildContent()],
            ),
    );
  }
}

class _VoiceChoice {
  final String name;
  final String locale;

  const _VoiceChoice({required this.name, required this.locale});

  @override
  bool operator ==(Object other) =>
      other is _VoiceChoice && other.name == name && other.locale == locale;

  @override
  int get hashCode => Object.hash(name, locale);
}
