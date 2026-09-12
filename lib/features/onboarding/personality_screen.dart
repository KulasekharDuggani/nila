import 'package:flutter/material.dart';
import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'state/onboarding_controller.dart';
import 'security_setup_screen.dart';

class PersonalityScreen extends StatefulWidget {
  final String assistantName;
  final String pronunciation;
  final OnboardingController controller;

  const PersonalityScreen({
    super.key,
    required this.assistantName,
    required this.pronunciation,
    required this.controller,
  });

  @override
  State<PersonalityScreen> createState() => _PersonalityScreenState();
}

class _PersonalityScreenState extends State<PersonalityScreen> {
  String selectedPersonality = 'Calm & gentle';

  final List<Map<String, String>> personalities = [
    {
      'title': 'Calm & gentle',
      'subtitle': 'Soft, reassuring, and patient.',
    },
    {
      'title': 'Friendly & casual',
      'subtitle': 'Warm, natural, and easygoing.',
    },
    {
      'title': 'Focused & practical',
      'subtitle': 'Clear, direct, and task-oriented.',
    },
    {
      'title': 'Minimal & quiet',
      'subtitle': 'Simple, private, and never overwhelming.',
    },
  ];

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
                'How would you like\nme to feel?',
                style: NilaTextStyles.greeting,
              ),

              const SizedBox(height: NilaSpacing.md),

              const Text(
                'Choose the style that feels most comfortable '
                'for you. You can change this anytime later.',
                style: NilaTextStyles.body,
              ),

              const SizedBox(height: NilaSpacing.xl),

              Expanded(
                child: ListView.separated(
                  itemCount: personalities.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: NilaSpacing.md),
                  itemBuilder: (context, index) {
                    final personality = personalities[index];
                    final title = personality['title']!;
                    final subtitle = personality['subtitle']!;
                    final selected = selectedPersonality == title;

                    return _PersonalityOption(
                      title: title,
                      subtitle: subtitle,
                      selected: selected,
                      onTap: () {
                        setState(() {
                          selectedPersonality = title;
                        });
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: NilaSpacing.md),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    widget.controller.setAssistantName(widget.assistantName);
                    widget.controller.setPronunciation(widget.pronunciation);
                    widget.controller.setPersonality(selectedPersonality);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SecuritySetupScreen(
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

class _PersonalityOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PersonalityOption({
    required this.title,
    required this.subtitle,
    required this.selected,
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
        width: double.infinity,
        padding: const EdgeInsets.all(NilaSpacing.md),
        decoration: BoxDecoration(
          color: NilaColors.surface,
          borderRadius: BorderRadius.circular(
            NilaSpacing.cardRadius,
          ),
          border: Border.all(
            color: selected
                ? NilaColors.primaryBlue
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? NilaColors.primaryBlue
                      : NilaColors.textMuted,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Center(
                      child: Icon(
                        Icons.circle,
                        size: 10,
                        color: NilaColors.primaryBlue,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: NilaSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: NilaTextStyles.sectionTitle,
                  ),
                  const SizedBox(height: NilaSpacing.xs),
                  Text(
                    subtitle,
                    style: NilaTextStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}