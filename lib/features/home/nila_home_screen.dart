import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../core/assistant/nila_assistant_service.dart';
import '../onboarding/state/onboarding_controller.dart';

class NilaHomeScreen extends StatefulWidget {
  final OnboardingController controller;

  const NilaHomeScreen({
    super.key,
    required this.controller,
  });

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

  @override
  void initState() {
    super.initState();

    assistantService = NilaAssistantService(
      getAssistantName: () =>
          widget.controller.data.identity.name,

      getPronunciation: () =>
          widget.controller.data.identity.pronunciation,

      getPersonality: () =>
          widget.controller.data.identity.personality,
    );

    _initializeSpeech();
    _initializeTts();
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
        debugPrint(
          'NILA speech error: ${error.errorMsg}',
        );

        if (!mounted) return;

        setState(() {
          isListening = false;
        });
      },
    );
  }

  Future<void> _initializeTts() async {
    await flutterTts.awaitSpeakCompletion(true);

    final voices = await flutterTts.getVoices;

    debugPrint('NILA available TTS voices:');

    for (final voice in voices) {
      debugPrint(voice.toString());
    }

    await flutterTts.setLanguage('te-IN');
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.0);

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
      debugPrint(
        'NILA TTS error: $message',
      );

      if (!mounted) return;

      setState(() {
        isSpeaking = false;
      });
    });
  }

  Future<void> _startListening() async {
    if (!speechToText.isAvailable) {
      debugPrint(
        'NILA speech recognition unavailable.',
      );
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

        if (result.finalResult &&
            result.recognizedWords.trim().isNotEmpty) {
          await _processUserSpeech(
            result.recognizedWords,
          );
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

    messages.add({
      'role': 'user',
      'text': input,
    });

    debugPrint('NILA heard: $input');

    final response =
        await assistantService.generateResponse(input);

    if (!mounted) return;

    setState(() {
      isThinking = false;
      assistantResponse = response;

      messages.add({
        'role': 'assistant',
        'text': response,
      });
    });

    debugPrint('NILA response: $response');

    await _speakResponse(response);
  }

  Future<void> _speakResponse(String response) async {
    if (response.trim().isEmpty) return;

    await flutterTts.stop();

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
  return SingleChildScrollView(
    physics: const BouncingScrollPhysics(),
    padding: const EdgeInsets.only(
      bottom: NilaSpacing.lg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: NilaSpacing.lg,
        ),

        Text(
          'Good evening, $name.',
          style: NilaTextStyles.greeting,
        ),

        const SizedBox(
          height: NilaSpacing.sm,
        ),

        const Text(
          'What can I help you with?',
          style: NilaTextStyles.body,
        ),

        const SizedBox(
          height: NilaSpacing.xl,
        ),

        const Text(
          'Talk to NILA',
          style: NilaTextStyles.sectionTitle,
        ),

        const SizedBox(
          height: NilaSpacing.md,
        ),

        GestureDetector(
          onTap: () => _selectTab(2),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: NilaSpacing.xl,
              horizontal: NilaSpacing.lg,
            ),
            decoration: BoxDecoration(
              color: NilaColors.surface,
              borderRadius: BorderRadius.circular(
                NilaSpacing.cardRadius,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.graphic_eq,
                  size: 56,
                  color: NilaColors.primaryBlue,
                ),

                const SizedBox(
                  height: NilaSpacing.md,
                ),

                Text(
                  '$name is ready',
                  style: NilaTextStyles.sectionTitle,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(
                  height: NilaSpacing.xs,
                ),

                const Text(
                  'Tap here to talk with NILA.',
                  style: NilaTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(
          height: NilaSpacing.xl,
        ),

        const Text(
          'Quick actions',
          style: NilaTextStyles.sectionTitle,
        ),

        const SizedBox(
          height: NilaSpacing.md,
        ),

        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.alarm_outlined,
                title: 'Reminder',
                onTap: () {
                  _showComingSoon('Reminders');
                },
              ),
            ),

            const SizedBox(
              width: NilaSpacing.sm,
            ),

            Expanded(
              child: _QuickAction(
                icon: Icons.photo_library_outlined,
                title: 'Memory',
                onTap: () {
                  _showComingSoon('Memories');
                },
              ),
            ),

            const SizedBox(
              width: NilaSpacing.sm,
            ),

            Expanded(
              child: _QuickAction(
                icon: Icons.nights_stay_outlined,
                title: 'Dream',
                onTap: () {
                  _showComingSoon('Dreams');
                },
              ),
            ),
          ],
        ),

        const SizedBox(
          height: NilaSpacing.xl,
        ),

        const Text(
          'NILA status',
          style: NilaTextStyles.sectionTitle,
        ),

        const SizedBox(
          height: NilaSpacing.md,
        ),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(
            NilaSpacing.md,
          ),
          decoration: BoxDecoration(
            color: NilaColors.surface,
            borderRadius: BorderRadius.circular(
              NilaSpacing.cardRadius,
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: NilaColors.primaryBlue,
              ),

              SizedBox(
                width: NilaSpacing.sm,
              ),

              Expanded(
                child: Text(
                  'Ready to listen and help.',
                  style: NilaTextStyles.body,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(
          height: NilaSpacing.lg,
        ),
      ],
    ),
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
            style: const TextStyle(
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
                          border: Border.all(
                            color:
                                NilaColors.primaryBlue,
                          ),
                        ),
                        child: const Icon(
                          Icons.graphic_eq,
                          size: 48,
                          color:
                              NilaColors.primaryBlue,
                        ),
                      ),
                      const SizedBox(
                        height: NilaSpacing.md,
                      ),
                      Text(
                        statusText,
                        style:
                            NilaTextStyles.sectionTitle,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message =
                        messages[index];

                    final isUser =
                        message['role'] == 'user';

                    return Align(
                      alignment: isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints:
                            const BoxConstraints(
                          maxWidth: 310,
                        ),
                        margin:
                            const EdgeInsets.only(
                          bottom: NilaSpacing.md,
                        ),
                        padding:
                            const EdgeInsets.all(
                          NilaSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: NilaColors.surface,
                          borderRadius:
                              BorderRadius.circular(
                            NilaSpacing.cardRadius,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUser ? 'You' : name,
                              style:
                                  NilaTextStyles.caption,
                            ),
                            const SizedBox(
                              height: NilaSpacing.xs,
                            ),
                            Text(
                              message['text']!,
                              style:
                                  NilaTextStyles.body,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        if (isThinking)
          Padding(
            padding: const EdgeInsets.only(
              bottom: NilaSpacing.md,
            ),
            child: Text(
              '$name is thinking...',
              style: NilaTextStyles.caption,
            ),
          ),

        Text(
          statusText,
          style: NilaTextStyles.caption,
        ),

        const SizedBox(height: NilaSpacing.md),

        SizedBox(
          width: double.infinity,
          height: 58,
          child: ElevatedButton.icon(
            onPressed: _toggleListening,
            icon: Icon(
              isListening
                  ? Icons.stop
                  : Icons.mic_none_outlined,
            ),
            label: Text(
              isListening
                  ? 'Stop listening'
                  : 'Talk to $name',
              style: NilaTextStyles.button,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  NilaColors.primaryBlue,
              foregroundColor:
                  NilaColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  NilaSpacing.buttonRadius,
                ),
              ),
              elevation: 0,
            ),
          ),
        ),

        const SizedBox(height: NilaSpacing.lg),
      ],
    );
  }

  Widget _buildPlaceholder(
    String title,
    IconData icon,
    String description,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(
          NilaSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 54,
              color: NilaColors.primaryBlue,
            ),
            const SizedBox(
              height: NilaSpacing.md,
            ),
            Text(
              title,
              style: NilaTextStyles.greeting,
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: NilaSpacing.sm,
            ),
            Text(
              description,
              style: NilaTextStyles.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$feature will be available in the next NILA update.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildCurrentPage(String name) {
    switch (selectedTab) {
      case 0:
        return _buildHomeContent(name);

      case 1:
        return _buildPlaceholder(
          'Memories',
          Icons.photo_library_outlined,
          'Save moments, photos and memories here.',
        );

      case 2:
        return _buildAssistantContent(name);

      case 3:
        return _buildPlaceholder(
          'Dreams',
          Icons.nights_stay_outlined,
          'Keep your dreams and thoughts in your diary.',
        );

      case 4:
        return _buildPlaceholder(
          'Settings',
          Icons.settings_outlined,
          'Manage your assistant and NILA preferences.',
        );

      default:
        return _buildHomeContent(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name =
        widget.controller.data.identity.name;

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
              const SizedBox(
                height: NilaSpacing.md,
              ),

              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration:
                        const BoxDecoration(
                      color: NilaColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.nightlight_outlined,
                      color:
                          NilaColors.primaryBlue,
                    ),
                  ),

                  const SizedBox(
                    width: NilaSpacing.md,
                  ),

                  Text(
                    name,
                    style: const TextStyle(
                      color:
                          NilaColors.textPrimary,
                      fontSize: 20,
                      fontWeight:
                          FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),

              Expanded(
                child: _buildCurrentPage(name),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar:
          _buildBottomNavigation(name),
    );
  }

  Widget _buildBottomNavigation(String name) {
  return SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(
        8,
        4,
        8,
        8,
      ),
      decoration: const BoxDecoration(
        color: NilaColors.background,
      ),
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
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              size: 23,
              color: selected
                  ? NilaColors.primaryBlue
                  : NilaColors.textMuted,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? NilaColors.primaryBlue
                    : NilaColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssistantNavButton
    extends StatelessWidget {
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
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: NilaColors.surface,
                border: Border.all(
                  color:
                      NilaColors.primaryBlue,
                  width: selected ? 2 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color:
                              NilaColors.primaryBlue
                                  .withOpacity(0.25),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                Icons.mic,
                size: 23,
                color:
                    NilaColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              name,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style: const TextStyle(
                color:
                    NilaColors.primaryBlue,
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
      borderRadius: BorderRadius.circular(
        NilaSpacing.cardRadius,
      ),
      child: Container(
        height: 92,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: NilaColors.surface,
          borderRadius: BorderRadius.circular(
            NilaSpacing.cardRadius,
          ),
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: NilaColors.primaryBlue,
              size: 25,
            ),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              style: NilaTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}