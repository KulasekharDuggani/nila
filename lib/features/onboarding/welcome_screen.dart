import 'package:flutter/material.dart';
import 'package:nila/app/theme/nila_colors.dart';
import 'package:nila/app/theme/nila_spacing.dart';
import 'package:nila/app/theme/nila_text_style.dart';
import 'package:nila/app/widgets/nila_logo.dart';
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

              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, progress, child) {
                  return Opacity(
                    opacity: progress,
                    child: Transform.scale(
                      scale: 0.8 + (0.2 * progress),
                      child: child,
                    ),
                  );
                },
                child: const NilaLogo(size: 88),
              ),

              const SizedBox(height: NilaSpacing.xl),

               Text(
                'Welcome to NILA',
                textAlign: TextAlign.center,
                style: NilaTextStyles.greeting,
              ),

              const SizedBox(height: NilaSpacing.md),

               Text(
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
                  child:  Text(
                    'Get Started',
                    style: NilaTextStyles.button,
                  ),
                ),
              ),

              const SizedBox(height: NilaSpacing.md),

               Text(
                'Your space stays yours.',
                style: NilaTextStyles.caption,
              ),

              const SizedBox(height: NilaSpacing.sm),

              Text(
                'Created by Sekhar Duggani',
                style: NilaTextStyles.caption.copyWith(
                  fontSize: 11,
                  color: NilaColors.textMuted,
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