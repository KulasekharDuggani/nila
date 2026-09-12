import 'package:flutter/material.dart';
import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'personality_screen.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'state/onboarding_controller.dart';

class PronunciationScreen extends StatefulWidget {
  final String assistantName;
  final OnboardingController controller;

  const PronunciationScreen({
    super.key,
    required this.assistantName,
    required this.controller,
  });

  @override
  State<PronunciationScreen> createState() => _PronunciationScreenState();
}

class _PronunciationScreenState extends State<PronunciationScreen> {
    final FlutterTts flutterTts = FlutterTts();
    bool ttsReady = false;
  late final TextEditingController pronunciationController;

  @override
  void initState() {
    super.initState();
    pronunciationController = TextEditingController(
      text: widget.assistantName,
    );
    _initializeTts();
  }
  
  Future<void> _initializeTts() async {
  await flutterTts.awaitSpeakCompletion(true);

  final result = await flutterTts.isLanguageAvailable('en-US');

  if (result == 1 || result == true) {
    await flutterTts.setLanguage('en-US');
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.0);

    if (mounted) {
      setState(() {
        ttsReady = true;
      });
    }
  }
}

  @override
  void dispose() {
    flutterTts.stop();
    pronunciationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Personalize'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(NilaSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: NilaSpacing.lg),

              const Text(
                'How should I\npronounce my name?',
                style: NilaTextStyles.greeting,
              ),

              const SizedBox(height: NilaSpacing.md),

              const Text(
                'Type the pronunciation the way you would '
                'naturally say it. This will help the voice '
                'assistant recognize and say the name correctly.',
                style: NilaTextStyles.body,
              ),

              const SizedBox(height: NilaSpacing.xl),

              TextField(
                controller: pronunciationController,
                style: const TextStyle(
                  color: NilaColors.textPrimary,
                  fontSize: 17,
                ),
                decoration: InputDecoration(
                  labelText: 'Pronunciation',
                  labelStyle: const TextStyle(
                    color: NilaColors.textSecondary,
                  ),
                  hintText: 'Example: Nee-la',
                  hintStyle: const TextStyle(
                    color: NilaColors.textMuted,
                  ),
                  filled: true,
                  fillColor: NilaColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      NilaSpacing.inputRadius,
                    ),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      NilaSpacing.inputRadius,
                    ),
                    borderSide: const BorderSide(
                      color: NilaColors.primaryBlue,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: NilaSpacing.lg),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final pronunciation =
                        pronunciationController.text.trim();

                    if (pronunciation.isEmpty) {
                      return;
                    }

                    await flutterTts.stop();
                    await flutterTts.setLanguage('en-US');
                    await flutterTts.setSpeechRate(0.45);
                    await flutterTts.setPitch(1.0);
                    await flutterTts.speak(pronunciation);
                  },
                  icon: const Icon(Icons.volume_up_outlined),
                  label: const Text('Hear pronunciation'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: NilaColors.primaryBlue,
                    side: const BorderSide(
                      color: NilaColors.primaryBlue,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        NilaSpacing.buttonRadius,
                      ),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    final pronunciation =
                        pronunciationController.text.trim();

                    if (pronunciation.isEmpty) {
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PersonalityScreen(
                          assistantName: widget.assistantName,
                          pronunciation: pronunciation,
                          controller: widget.controller,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NilaColors.primaryBlue,
                    foregroundColor: NilaColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        NilaSpacing.buttonRadius,
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continue',
                    style: NilaTextStyles.button,
                  ),
                ),
              ),

              const SizedBox(height: NilaSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}