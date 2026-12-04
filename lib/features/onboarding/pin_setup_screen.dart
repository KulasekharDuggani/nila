import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../core/security/secure_storage_service.dart';
import '../home/nila_home_screen.dart';
import 'state/onboarding_controller.dart';
import '../../core/security/nila_auth_service.dart';
import '../../core/security/nila_profile_service.dart';

class PinSetupScreen extends StatefulWidget {
  final OnboardingController controller;

  const PinSetupScreen({
    super.key,
    required this.controller,
  });

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  final SecureStorageService secureStorage =
      SecureStorageService();
  
  final NilaProfileService profileService =
      NilaProfileService.instance;

  final TextEditingController pinController =
      TextEditingController();

  final TextEditingController confirmPinController =
      TextEditingController();

  bool obscurePin = true;
  bool obscureConfirmPin = true;

  String? errorMessage;
  bool isSaving = false;

  @override
  void dispose() {
    pinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final pin = pinController.text.trim();
    final confirmPin = confirmPinController.text.trim();

    setState(() {
      errorMessage = null;
    });

    if (pin.length != 4 || confirmPin.length != 4) {
      setState(() {
        errorMessage = 'Please enter a 4-digit PIN.';
      });
      return;
    }

    if (pin != confirmPin) {
      setState(() {
        errorMessage = 'PINs do not match.';
      });
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await secureStorage.savePin(pin);

      await secureStorage.saveAssistantConfiguration(
        assistantName:
            widget.controller.data.identity.name,
        pronunciation:
            widget.controller.data.identity.pronunciation,
        personality:
            widget.controller.data.identity.personality,
      );

      if (NilaAuthService.instance.isSignedIn) {
        await profileService.createProfile();
      }

      debugPrint('PIN saved securely.');
      debugPrint(
        'Assistant configuration saved securely.',
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => NilaHomeScreen(
            controller: widget.controller,
          ),
        ),
        (route) => false,
      );
    } catch (error) {
      debugPrint(
        'NILA setup error: $error',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        isSaving = false;
        errorMessage =
            'Something went wrong while saving your setup.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Set PIN'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(
            NilaSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: NilaSpacing.lg,
              ),

               Text(
                'Create your\nNILA PIN.',
                style: NilaTextStyles.greeting,
              ),

              const SizedBox(
                height: NilaSpacing.md,
              ),

               Text(
                'This PIN will be used as your private '
                'fallback when unlocking NILA.',
                style: NilaTextStyles.body,
              ),

              const SizedBox(
                height: NilaSpacing.xl,
              ),

              TextField(
                controller: pinController,
                keyboardType:
                    TextInputType.number,
                obscureText: obscurePin,
                maxLength: 4,
                style:  TextStyle(
                  color: NilaColors.textPrimary,
                  fontSize: 20,
                  letterSpacing: 8,
                ),
                decoration: InputDecoration(
                  labelText: 'Create PIN',
                  labelStyle:  TextStyle(
                    color:
                        NilaColors.textSecondary,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor:
                      NilaColors.surface,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePin =
                            !obscurePin;
                      });
                    },
                    icon: Icon(
                      obscurePin
                          ? Icons
                              .visibility_outlined
                          : Icons
                              .visibility_off_outlined,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      NilaSpacing.inputRadius,
                    ),
                    borderSide:
                        BorderSide.none,
                  ),
                  focusedBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      NilaSpacing.inputRadius,
                    ),
                    borderSide:
                         BorderSide(
                      color:
                          NilaColors.primaryBlue,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: NilaSpacing.md,
              ),

              TextField(
                controller:
                    confirmPinController,
                keyboardType:
                    TextInputType.number,
                obscureText:
                    obscureConfirmPin,
                maxLength: 4,
                style:  TextStyle(
                  color: NilaColors.textPrimary,
                  fontSize: 20,
                  letterSpacing: 8,
                ),
                decoration: InputDecoration(
                  labelText: 'Confirm PIN',
                  labelStyle:  TextStyle(
                    color:
                        NilaColors.textSecondary,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor:
                      NilaColors.surface,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscureConfirmPin =
                            !obscureConfirmPin;
                      });
                    },
                    icon: Icon(
                      obscureConfirmPin
                          ? Icons
                              .visibility_outlined
                          : Icons
                              .visibility_off_outlined,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      NilaSpacing.inputRadius,
                    ),
                    borderSide:
                        BorderSide.none,
                  ),
                  focusedBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      NilaSpacing.inputRadius,
                    ),
                    borderSide:
                         BorderSide(
                      color:
                          NilaColors.primaryBlue,
                    ),
                  ),
                ),
              ),

              if (errorMessage != null) ...[
                const SizedBox(
                  height: NilaSpacing.md,
                ),
                Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 14,
                  ),
                ),
              ],

              const SizedBox(
                height: NilaSpacing.xl,
              ),

              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.all(
                  NilaSpacing.md,
                ),
                decoration:
                    BoxDecoration(
                  color: NilaColors.surface,
                  borderRadius:
                      BorderRadius.circular(
                    NilaSpacing.cardRadius,
                  ),
                ),
                child:  Row(
                  children: [
                    Icon(
                      Icons.security_outlined,
                      color:
                          NilaColors.safetyGreen,
                    ),
                    SizedBox(
                      width: NilaSpacing.md,
                    ),
                    Expanded(
                      child: Text(
                        'Never share your NILA PIN with anyone.',
                        style:
                            NilaTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: NilaSpacing.xl,
              ),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed:
                      isSaving ? null : _continue,
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        NilaColors.primaryBlue,
                    foregroundColor:
                        NilaColors.textPrimary,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        NilaSpacing
                            .buttonRadius,
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      :  Text(
                          'Continue',
                          style:
                              NilaTextStyles.button,
                        ),
                ),
              ),

              const SizedBox(
                height: NilaSpacing.lg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}