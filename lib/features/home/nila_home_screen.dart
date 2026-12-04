import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../app/widgets/nila_user_avatar.dart';
import '../../core/assistant/nila_assistant_service.dart';
import '../../core/security/nila_auth_service.dart';
import '../auth/auth_gate.dart';
import '../onboarding/state/onboarding_controller.dart';
import '../profile/user_profile_screen.dart';
import '../settings/services/nila_profile_preferences_service.dart';
import '../settings/services/nila_settings_preferences_service.dart';
import '../security/memories/memories_screen.dart';
import '../security/memories/services/memory_service.dart';
import '../notifications/memory_notification_service.dart';
import '../notifications/nila_notification_service.dart';
import '../notifications/nila_notifications_screen.dart';
import '../dreams/dreams_screen.dart';
import '../messaging/scheduled_messages_screen.dart';
import '../messaging/services/scheduled_message_service.dart';
import '../reminders/reminders_screen.dart';
import '../reminders/services/reminder_service.dart';
import '../settings/settings_screen.dart';

class NilaHomeScreen extends StatefulWidget {
  final OnboardingController controller;

  const NilaHomeScreen({super.key, required this.controller});

  @override
  State<NilaHomeScreen> createState() => _NilaHomeScreenState();
}

class _NilaHomeScreenState extends State<NilaHomeScreen> {
  final stt.SpeechToText speechToText = stt.SpeechToText();
  final FlutterTts flutterTts = FlutterTts();

  late final NilaAssistantService assistantService;

  bool isListening = false;
  bool isSpeaking = false;
  bool isThinking = false;

  String recognizedText = '';
  String assistantResponse = '';

  final List<Map<String, String>> messages = [];

  int selectedTab = 0;

  final MemoryService _memoryService = MemoryService();
  final ReminderService _reminderService = ReminderService();
  final ScheduledMessageService _scheduledMessageService =
      ScheduledMessageService();
  final NilaNotificationService _notificationService =
      NilaNotificationService.instance;
  int _unreadNotificationCount = 0;
  Timer? _notificationRefreshTimer;
  NilaProfilePreferences _profilePreferences = const NilaProfilePreferences();

  @override
  void initState() {
    super.initState();

    assistantService = NilaAssistantService(
      getAssistantName: () => widget.controller.data.identity.name,

      getPronunciation: () => widget.controller.data.identity.pronunciation,

      getPersonality: () => widget.controller.data.identity.personality,
    );

    _initializeSpeech();
    _initializeTts();
    _initializeNotifications();
    _loadProfilePreferences();
    _notificationRefreshTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _refreshNotificationCount(),
    );
  }

  Future<void> _loadProfilePreferences() async {
    final scopeKey = NilaAuthService.instance.currentUser?.id ?? 'local_user';
    final prefs = await NilaProfilePreferencesService.instance.load(scopeKey);
    if (!mounted) return;
    setState(() {
      _profilePreferences = prefs;
    });
  }

  Future<void> _initializeNotifications() async {
    try {
      final memories = await _memoryService.loadMemories();
      await MemoryNotificationService.instance.syncMemoryAnniversaries(
        memories,
      );
      await _reminderService.syncNotifications();
      await _scheduledMessageService.syncNotifications();
      await _refreshNotificationCount();
    } catch (error) {
      debugPrint('NILA notification setup error: $error');
    }
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const NilaNotificationsScreen()),
    );
    await _refreshNotificationCount();
  }

  Future<void> _refreshNotificationCount() async {
    final unreadCount = await _notificationService.getUnreadCount();
    if (!mounted || unreadCount == _unreadNotificationCount) return;
    setState(() {
      _unreadNotificationCount = unreadCount;
    });
  }

  Future<void> _showLogoutSheet() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: NilaColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              NilaSpacing.lg,
              NilaSpacing.md,
              NilaSpacing.lg,
              NilaSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: NilaColors.textMuted.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: NilaSpacing.lg),
                Row(
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      color: Colors.redAccent,
                      size: 26,
                    ),
                    SizedBox(width: NilaSpacing.sm),
                    Text(
                      'Log out of NILA?',
                      style: NilaTextStyles.sectionTitle,
                    ),
                  ],
                ),
                const SizedBox(height: NilaSpacing.sm),
                Text(
                  'Are you sure you really want to log out? You will return to the login page.',
                  style: NilaTextStyles.body,
                ),
                const SizedBox(height: NilaSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () =>
                              Navigator.of(sheetContext).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: NilaColors.textPrimary,
                            side: BorderSide(color: NilaColors.textMuted),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                NilaSpacing.buttonRadius,
                              ),
                            ),
                          ),
                          child: Text('No', style: NilaTextStyles.button),
                        ),
                      ),
                    ),
                    const SizedBox(width: NilaSpacing.md),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(sheetContext).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                NilaSpacing.buttonRadius,
                              ),
                            ),
                          ),
                          child: Text('Yes', style: NilaTextStyles.button),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await NilaAuthService.instance.signOut();
    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  Widget _buildLogoutButton() {
    return IconButton(
      onPressed: _showLogoutSheet,
      tooltip: 'Log out',
      icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
    );
  }

  Future<void> _openUserProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UserProfileScreen(controller: widget.controller),
      ),
    );
    await _loadProfilePreferences();
  }

  Widget _buildProfileButton() {
    return Tooltip(
      message: 'User profile',
      child: InkWell(
        onTap: _openUserProfile,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: NilaUserAvatar(
            preferences: _profilePreferences,
            size: 36,
            showEditBadge: false,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationButton() {
    final count = _unreadNotificationCount;
    return IconButton(
      onPressed: _openNotifications,
      tooltip: 'Notifications',
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.notifications_none_outlined,
            color: NilaColors.textPrimary,
          ),
          if (count > 0)
            Positioned(
              right: -2,
              top: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: NilaColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _initializeSpeech() async {
    await speechToText.initialize(
      onStatus: (status) {
        if (!mounted) return;

        setState(() {
          isListening = status == 'listening';
        });
      },
      onError: (error) {
        debugPrint('NILA speech error: ${error.errorMsg}');

        if (!mounted) return;

        setState(() {
          isListening = false;
        });
      },
    );
  }

  Future<void> _initializeTts() async {
    await flutterTts.awaitSpeakCompletion(true);
    final voice = await NilaSettingsPreferencesService.instance
        .loadVoiceSettings();
    await flutterTts.setLanguage(voice.language);
    await flutterTts.setSpeechRate(voice.speechRate);
    await flutterTts.setPitch(voice.pitch);
    if (voice.voiceName != null && voice.voiceLocale != null) {
      await flutterTts.setVoice({
        'name': voice.voiceName!,
        'locale': voice.voiceLocale!,
      });
    }

    flutterTts.setStartHandler(() {
      if (!mounted) return;

      setState(() {
        isSpeaking = true;
      });
    });

    flutterTts.setCompletionHandler(() {
      if (!mounted) return;

      setState(() {
        isSpeaking = false;
      });
    });

    flutterTts.setCancelHandler(() {
      if (!mounted) return;

      setState(() {
        isSpeaking = false;
      });
    });

    flutterTts.setErrorHandler((message) {
      debugPrint('NILA TTS error: $message');

      if (!mounted) return;

      setState(() {
        isSpeaking = false;
      });
    });
  }

  Future<void> _startListening() async {
    if (!speechToText.isAvailable) {
      debugPrint('NILA speech recognition unavailable.');
      return;
    }

    await flutterTts.stop();

    if (mounted) {
      setState(() {
        isSpeaking = false;
        recognizedText = '';
        assistantResponse = '';
        isThinking = false;
        isListening = true;
      });
    }

    await speechToText.listen(
      onResult: (result) async {
        if (!mounted) return;

        setState(() {
          recognizedText = result.recognizedWords;
        });

        if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
          await _processUserSpeech(result.recognizedWords);
        }
      },
    );
  }

  Future<void> _stopListening() async {
    await speechToText.stop();

    if (!mounted) return;

    setState(() {
      isListening = false;
    });
  }

  Future<void> _processUserSpeech(String input) async {
    await speechToText.stop();

    if (mounted) {
      setState(() {
        isListening = false;
        isThinking = true;
        recognizedText = input;
      });
    }

    messages.add({'role': 'user', 'text': input});

    debugPrint('NILA heard: $input');

    final response = await assistantService.generateResponse(input);

    if (!mounted) return;

    setState(() {
      isThinking = false;
      assistantResponse = response;

      messages.add({'role': 'assistant', 'text': response});
    });

    debugPrint('NILA response: $response');

    await _speakResponse(response);
  }

  Future<void> _speakResponse(String response) async {
    if (response.trim().isEmpty) return;
    final preferences = NilaSettingsPreferencesService.instance;
    final aiSettings = await preferences.loadAiSettings();
    if (!aiSettings.speakResponses) return;
    final voice = await preferences.loadVoiceSettings();

    await flutterTts.stop();
    await flutterTts.setLanguage(voice.language);
    await flutterTts.setSpeechRate(voice.speechRate);
    await flutterTts.setPitch(voice.pitch);
    if (voice.voiceName != null && voice.voiceLocale != null) {
      await flutterTts.setVoice({
        'name': voice.voiceName!,
        'locale': voice.voiceLocale!,
      });
    }

    if (mounted) {
      setState(() {
        isSpeaking = true;
      });
    }

    await flutterTts.speak(response);
  }

  Future<void> _toggleListening() async {
    if (isListening) {
      await _stopListening();
    } else {
      await _startListening();
    }
  }

  void _selectTab(int index) {
    setState(() {
      selectedTab = index;
    });
  }

  Widget _buildHomeContent(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: NilaSpacing.sm),
        Text(
          'Good evening, $name.',
          style: NilaTextStyles.greeting.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 2),
        Text('What can I help you with?', style: NilaTextStyles.body),
        const SizedBox(height: NilaSpacing.md),
        Text('Talk to NILA', style: NilaTextStyles.sectionTitle),
        const SizedBox(height: NilaSpacing.sm),
        Expanded(
          child: GestureDetector(
            onTap: () => _selectTab(2),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: NilaSpacing.md,
                horizontal: NilaSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: NilaColors.surface,
                borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.graphic_eq,
                    size: 46,
                    color: NilaColors.primaryBlue,
                  ),
                  const SizedBox(height: NilaSpacing.sm),
                  Text(
                    '$name is ready',
                    style: NilaTextStyles.sectionTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap here to talk with NILA.',
                    style: NilaTextStyles.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: NilaSpacing.md),
        Text('Quick actions', style: NilaTextStyles.sectionTitle),
        const SizedBox(height: NilaSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.schedule_send_outlined,
                title: 'Schedule',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ScheduledMessagesScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: NilaSpacing.sm),
            Expanded(
              child: _QuickAction(
                icon: Icons.alarm_outlined,
                title: 'Reminder',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RemindersScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: NilaSpacing.sm),
            Expanded(
              child: _QuickAction(
                icon: Icons.photo_library_outlined,
                title: 'Memory',
                onTap: () => _selectTab(1),
              ),
            ),
            const SizedBox(width: NilaSpacing.sm),
            Expanded(
              child: _QuickAction(
                icon: Icons.nights_stay_outlined,
                title: 'Dream',
                onTap: () => _selectTab(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: NilaSpacing.md),
        Text('NILA status', style: NilaTextStyles.sectionTitle),
        const SizedBox(height: NilaSpacing.sm),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: NilaSpacing.md,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: NilaColors.surface,
            borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline, color: NilaColors.primaryBlue),
              SizedBox(width: NilaSpacing.sm),
              Expanded(
                child: Text(
                  'Ready to listen and help.',
                  style: NilaTextStyles.body,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: NilaSpacing.xs),
      ],
    );
  }

  Widget _buildAssistantContent(String name) {
    final String statusText;

    if (isListening) {
      statusText = 'Listening...';
    } else if (isThinking) {
      statusText = 'Thinking...';
    } else if (isSpeaking) {
      statusText = 'Speaking...';
    } else {
      statusText = '$name is ready';
    }

    return Column(
      children: [
        const SizedBox(height: NilaSpacing.lg),

        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            name,
            style: TextStyle(
              color: NilaColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ),

        const SizedBox(height: NilaSpacing.lg),

        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: NilaColors.surface,
                          border: Border.all(color: NilaColors.primaryBlue),
                        ),
                        child: Icon(
                          Icons.graphic_eq,
                          size: 48,
                          color: NilaColors.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: NilaSpacing.md),
                      Text(statusText, style: NilaTextStyles.sectionTitle),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];

                    final isUser = message['role'] == 'user';

                    return Align(
                      alignment: isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 310),
                        margin: const EdgeInsets.only(bottom: NilaSpacing.md),
                        padding: const EdgeInsets.all(NilaSpacing.md),
                        decoration: BoxDecoration(
                          color: NilaColors.surface,
                          borderRadius: BorderRadius.circular(
                            NilaSpacing.cardRadius,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUser ? 'You' : name,
                              style: NilaTextStyles.caption,
                            ),
                            const SizedBox(height: NilaSpacing.xs),
                            Text(message['text']!, style: NilaTextStyles.body),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        if (isThinking)
          Padding(
            padding: const EdgeInsets.only(bottom: NilaSpacing.md),
            child: Text('$name is thinking...', style: NilaTextStyles.caption),
          ),

        Text(statusText, style: NilaTextStyles.caption),

        const SizedBox(height: NilaSpacing.md),

        SizedBox(
          width: double.infinity,
          height: 58,
          child: ElevatedButton.icon(
            onPressed: _toggleListening,
            icon: Icon(isListening ? Icons.stop : Icons.mic_none_outlined),
            label: Text(
              isListening ? 'Stop listening' : 'Talk to $name',
              style: NilaTextStyles.button,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: NilaColors.primaryBlue,
              foregroundColor: NilaColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NilaSpacing.buttonRadius),
              ),
              elevation: 0,
            ),
          ),
        ),

        const SizedBox(height: NilaSpacing.lg),
      ],
    );
  }

  Widget _buildCurrentPage(String name) {
    switch (selectedTab) {
      case 0:
        return _buildHomeContent(name);

      case 1:
        return const MemoriesScreen();

      case 2:
        return _buildAssistantContent(name);

      case 3:
        return const DreamsScreen();

      case 4:
        return SettingsScreen(
          controller: widget.controller,
          onSettingsChanged: () {
            _loadProfilePreferences();
            if (mounted) {
              setState(() {});
            }
          },
        );

      default:
        return _buildHomeContent(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.controller.data.identity.name;

    return Scaffold(
      backgroundColor: NilaColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NilaSpacing.lg,
            0,
            NilaSpacing.lg,
            NilaSpacing.sm,
          ),
          child: Column(
            children: [
              const SizedBox(height: NilaSpacing.md),

              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: NilaColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.nightlight_outlined,
                      color: NilaColors.primaryBlue,
                    ),
                  ),

                  const SizedBox(width: NilaSpacing.md),

                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        color: NilaColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  if (selectedTab == 4)
                    _buildLogoutButton()
                  else ...[
                    _buildNotificationButton(),
                    const SizedBox(width: NilaSpacing.xs),
                    _buildProfileButton(),
                  ],
                ],
              ),

              Expanded(
                child: selectedTab == 1
                    ? OverflowBox(
                        alignment: Alignment.topCenter,
                        minWidth: MediaQuery.of(context).size.width,
                        maxWidth: MediaQuery.of(context).size.width,
                        child: const MemoriesScreen(),
                      )
                    : _buildCurrentPage(name),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: _buildBottomNavigation(name),
    );
  }

  Widget _buildBottomNavigation(String name) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        decoration: BoxDecoration(color: NilaColors.background),
        child: SizedBox(
          height: 76,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _NavButton(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                selected: selectedTab == 0,
                onTap: () => _selectTab(0),
              ),

              _NavButton(
                icon: Icons.photo_library_outlined,
                selectedIcon: Icons.photo_library,
                label: 'Memories',
                selected: selectedTab == 1,
                onTap: () => _selectTab(1),
              ),

              _AssistantNavButton(
                name: name,
                selected: selectedTab == 2,
                onTap: () => _selectTab(2),
              ),

              _NavButton(
                icon: Icons.nights_stay_outlined,
                selectedIcon: Icons.nights_stay,
                label: 'Dreams',
                selected: selectedTab == 3,
                onTap: () => _selectTab(3),
              ),

              _NavButton(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings,
                label: 'Settings',
                selected: selectedTab == 4,
                onTap: () => _selectTab(4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _notificationRefreshTimer?.cancel();
    speechToText.stop();
    flutterTts.stop();
    super.dispose();
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              size: 23,
              color: selected ? NilaColors.primaryBlue : NilaColors.textMuted,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: selected ? NilaColors.primaryBlue : NilaColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssistantNavButton extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _AssistantNavButton({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: NilaColors.surface,
                border: Border.all(
                  color: NilaColors.primaryBlue,
                  width: selected ? 2 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: NilaColors.primaryBlue.withOpacity(0.25),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: Icon(Icons.mic, size: 23, color: NilaColors.primaryBlue),
            ),
            const SizedBox(height: 2),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: NilaColors.primaryBlue,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
      child: Container(
        height: 82,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: NilaColors.surface,
          borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: NilaColors.primaryBlue, size: 25),
            const SizedBox(height: 7),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: NilaTextStyles.caption.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
