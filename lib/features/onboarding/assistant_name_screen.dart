import 'package:flutter/material.dart';
import 'package:nila/features/onboarding/state/onboarding_controller.dart';
import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'pronunciation_screen.dart';


class AssistantNameScreen extends StatefulWidget {
  final OnboardingController controller;

  const AssistantNameScreen({
    super.key,
    required this.controller,
  });

  @override
  State<AssistantNameScreen> createState() => _AssistantNameScreenState();
}

class _AssistantNameScreenState extends State<AssistantNameScreen> {
  bool useNila = true;
  final TextEditingController nameController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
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
                'What would you like\nto call me?',
                style: NilaTextStyles.greeting,
              ),

              const SizedBox(height: NilaSpacing.md),

              const Text(
                'NILA is my default name. You can keep it '
                'or choose a name that feels more personal to you.',
                style: NilaTextStyles.body,
              ),

              const SizedBox(height: NilaSpacing.xl),

              // Default NILA option
              _NameOption(
                title: 'NILA',
                subtitle: 'Keep the default name',
                selected: useNila,
                onTap: () {
                  setState(() {
                    useNila = true;
                  });
                },
              ),

              const SizedBox(height: NilaSpacing.md),

              // Custom name option
              _NameOption(
                title: 'Custom name',
                subtitle: 'Choose your own name',
                selected: !useNila,
                onTap: () {
                  setState(() {
                    useNila = false;
                  });
                },
              ),

              if (!useNila) ...[
                const SizedBox(height: NilaSpacing.md),

                TextField(
                  controller: nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(
                    color: NilaColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter a name',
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
              ],

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    final assistantName = useNila
                        ? 'NILA'
                        : nameController.text.trim();

                    if (!useNila && assistantName.isEmpty) {
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PronunciationScreen(
                          assistantName: assistantName,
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

class _NameOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _NameOption({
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