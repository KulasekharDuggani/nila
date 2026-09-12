import 'package:flutter/material.dart';
import 'package:nila/app/theme/nila_colors.dart';
import 'package:nila/app/theme/nila_spacing.dart';
import 'package:nila/app/theme/nila_text_style.dart';
import 'assistant_name_screen.dart';
import 'state/onboarding_controller.dart';

class WelcomeScreen extends StatelessWidget {
  final OnboardingController controller;

  const WelcomeScreen({
    super.key,
    required this.controller,
  });


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NilaSpacing.lg,
          ),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // NILA identity
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: NilaColors.primaryBlue.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: NilaColors.primaryBlue.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'N',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                      color: NilaColors.primaryBlue,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: NilaSpacing.xl),

              const Text(
                'Welcome to NILA',
                textAlign: TextAlign.center,
                style: NilaTextStyles.greeting,
              ),

              const SizedBox(height: NilaSpacing.md),

              const Text(
                'A private space for your dreams,\n'
                'your plans, your people, and your safety.',
                textAlign: TextAlign.center,
                style: NilaTextStyles.body,
              ),

              const Spacer(),

              // Continue button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssistantNameScreen(
                          controller: controller,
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
                    'Get Started',
                    style: NilaTextStyles.button,
                  ),
                ),
              ),

              const SizedBox(height: NilaSpacing.md),

              const Text(
                'Your space stays yours.',
                style: NilaTextStyles.caption,
              ),

              const SizedBox(height: NilaSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}