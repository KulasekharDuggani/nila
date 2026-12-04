import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'pin_setup_screen.dart';
import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../core/security/biometric_account_service.dart';
import '../../core/security/nila_auth_service.dart';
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
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool useBiometrics = true;
  bool isLinking = false;

  Future<void> _continueToPinSetup() async {
    if (useBiometrics) {
      final user = NilaAuthService.instance.currentUser;
      final password = NilaAuthService.instance.sessionPassword;
      if (user != null &&
          user.email != null &&
          password != null &&
          password.isNotEmpty) {
        setState(() {
          isLinking = true;
        });
        try {
          final biometricService = BiometricAccountService.instance;
          final alreadyLinked = await biometricService.isLinkedToUser(user.id);
          final linkedToOther =
              await biometricService.isLinkedToDifferentUser(user.id);

          if (!alreadyLinked && !linkedToOther) {
            final supported = await _localAuth.isDeviceSupported();
            final enrolled = supported
                ? await _localAuth.getAvailableBiometrics()
                : <BiometricType>[];
            if (enrolled.isNotEmpty) {
              final verified = await _localAuth.authenticate(
                localizedReason:
                    'Scan your fingerprint to link biometric login to ${user.email}',
                biometricOnly: true,
                persistAcrossBackgrounding: true,
              );
              if (verified) {
                await biometricService.linkAccount(
                  userId: user.id,
                  email: user.email!,
                  password: password,
                );
              }
            }
          }
        } catch (_) {
          // Proceed to PIN setup even if biometric registration is skipped.
        } finally {
          if (mounted) {
            setState(() {
              isLinking = false;
            });
          }
        }
      }
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PinSetupScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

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

               Text(
                'Keep NILA\nprivate.',
                style: NilaTextStyles.greeting,
              ),

              const SizedBox(height: NilaSpacing.md),

               Text(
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
                child:  Column(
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
                     Icon(
                      Icons.fingerprint,
                      color: NilaColors.safetyGreen,
                      size: 30,
                    ),
                    const SizedBox(width: NilaSpacing.md),
                     Expanded(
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
                  onPressed: isLinking ? null : _continueToPinSetup,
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