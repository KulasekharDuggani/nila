import 'package:flutter/material.dart';
import 'pin_setup_screen.dart';
import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'state/onboarding_controller.dart';

class SecuritySetupScreen extends StatefulWidget {
  final OnboardingController controller;

  const SecuritySetupScreen({
    super.key,
    required this.controller,
  });

  @override
  State<SecuritySetupScreen> createState() => _SecuritySetupScreenState();
}

class _SecuritySetupScreenState extends State<SecuritySetupScreen> {
  bool useBiometrics = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Security'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(NilaSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: NilaSpacing.lg),

              const Text(
                'Keep NILA\nprivate.',
                style: NilaTextStyles.greeting,
              ),

              const SizedBox(height: NilaSpacing.md),

              const Text(
                'Your personal space should stay yours. '
                'Choose how you want to protect it.',
                style: NilaTextStyles.body,
              ),

              const SizedBox(height: NilaSpacing.xl),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(NilaSpacing.lg),
                decoration: BoxDecoration(
                  color: NilaColors.surface,
                  borderRadius: BorderRadius.circular(
                    NilaSpacing.cardRadius,
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: NilaColors.primaryBlue,
                      size: 30,
                    ),
                    SizedBox(height: NilaSpacing.md),
                    Text(
                      'App PIN',
                      style: NilaTextStyles.sectionTitle,
                    ),
                    SizedBox(height: NilaSpacing.xs),
                    Text(
                      'A private PIN will protect NILA '
                      'when you open the app.',
                      style: NilaTextStyles.caption,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: NilaSpacing.md),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: NilaSpacing.lg,
                  vertical: NilaSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: NilaColors.surface,
                  borderRadius: BorderRadius.circular(
                    NilaSpacing.cardRadius,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.fingerprint,
                      color: NilaColors.safetyGreen,
                      size: 30,
                    ),
                    const SizedBox(width: NilaSpacing.md),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Use fingerprint',
                            style: NilaTextStyles.sectionTitle,
                          ),
                          SizedBox(height: NilaSpacing.xs),
                          Text(
                            'Unlock NILA quickly with your fingerprint.',
                            style: NilaTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: useBiometrics,
                      onChanged: (value) {
                        setState(() {
                          useBiometrics = value;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PinSetupScreen(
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
                    'Set up security',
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