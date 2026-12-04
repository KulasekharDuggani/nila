import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../core/security/biometric_account_service.dart';
import '../../core/security/nila_auth_service.dart';
import '../../core/security/secure_storage_service.dart';

class PinUnlockScreen extends StatefulWidget {
  final VoidCallback? onUnlocked;

  const PinUnlockScreen({
    super.key,
    this.onUnlocked,
  });

  @override
  State<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends State<PinUnlockScreen> {
  final TextEditingController pinController =
      TextEditingController();

  final SecureStorageService secureStorage =
      SecureStorageService();

  final LocalAuthentication localAuth =
      LocalAuthentication();

  String? errorMessage;

  bool isChecking = false;
  bool obscurePin = true;
  bool biometricAvailable = false;
  bool isAuthenticatingBiometrically = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prepareBiometricAuthentication();
    });
  }

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  Future<void> _prepareBiometricAuthentication() async {
    try {
      final currentUserId = NilaAuthService.instance.currentUser?.id;
      if (currentUserId != null &&
          await BiometricAccountService.instance
              .isLinkedToDifferentUser(currentUserId)) {
        if (!mounted) {
          return;
        }
        setState(() {
          biometricAvailable = false;
        });
        return;
      }

      final isSupported =
          await localAuth.isDeviceSupported();

      if (!isSupported) {
        return;
      }

      final availableBiometrics =
          await localAuth.getAvailableBiometrics();

      debugPrint(
        'NILA: Available biometrics = $availableBiometrics',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        biometricAvailable =
            availableBiometrics.isNotEmpty;
      });

      if (biometricAvailable) {
        await _authenticateWithBiometric();
      }
    } catch (error) {
      debugPrint(
        'NILA: Biometric setup failed: $error',
      );
    }
  }

  Future<void> _unlock() async {
    final pin = pinController.text.trim();

    setState(() {
      errorMessage = null;
    });

    if (pin.length != 4) {
      setState(() {
        errorMessage = 'Enter your 4-digit PIN.';
      });
      return;
    }

    setState(() {
      isChecking = true;
    });

    final isCorrect =
        await secureStorage.verifyPin(pin);

    if (!mounted) {
      return;
    }

    setState(() {
      isChecking = false;
    });

    if (isCorrect) {
      debugPrint(
        'PIN verified successfully.',
      );

      widget.onUnlocked?.call();
      return;
    }

    setState(() {
      errorMessage =
          'Incorrect PIN. Please try again.';
      pinController.clear();
    });
  }

  Future<void> _authenticateWithBiometric() async {
    if (isAuthenticatingBiometrically ||
        isChecking ||
        !biometricAvailable) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isAuthenticatingBiometrically = true;
      errorMessage = null;
    });

    try {
      final didAuthenticate =
          await localAuth.authenticate(
        localizedReason:
            'Use your fingerprint or biometric to unlock NILA',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );

      if (!mounted) {
        return;
      }

      if (didAuthenticate) {
        debugPrint(
          'NILA: Biometric authentication successful.',
        );

        widget.onUnlocked?.call();
        return;
      }

      debugPrint(
        'NILA: Biometric authentication cancelled or failed.',
      );
    } on LocalAuthException catch (error) {
      debugPrint(
        'NILA: Biometric authentication error: $error',
      );
    } catch (error) {
      debugPrint(
        'NILA: Unexpected biometric error: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          isAuthenticatingBiometrically = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(NilaSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: NilaSpacing.lg),

              Container(
                width: 72,
                height: 72,
                decoration:  BoxDecoration(
                  color: NilaColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  biometricAvailable
                      ? Icons.fingerprint
                      : Icons.lock_outline,
                  color: NilaColors.primaryBlue,
                  size: 38,
                ),
              ),

              const SizedBox(height: NilaSpacing.xl),

               Text(
                'Welcome back.',
                style: NilaTextStyles.greeting,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: NilaSpacing.md),

              Text(
                biometricAvailable
                    ? 'Use your fingerprint or enter your PIN to continue.'
                    : 'Enter your NILA PIN to continue.',
                style: NilaTextStyles.body,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: NilaSpacing.xl),

              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                obscureText: obscurePin,
                maxLength: 4,
                textAlign: TextAlign.center,
                style:  TextStyle(
                  color: NilaColors.textPrimary,
                  fontSize: 24,
                  letterSpacing: 10,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  hintStyle:  TextStyle(
                    color: NilaColors.textMuted,
                    letterSpacing: 8,
                  ),
                  filled: true,
                  fillColor: NilaColors.surface,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePin = !obscurePin;
                      });
                    },
                    icon: Icon(
                      obscurePin
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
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
                    borderSide:  BorderSide(
                      color: NilaColors.primaryBlue,
                    ),
                  ),
                ),
              ),

              if (errorMessage != null) ...[
                const SizedBox(height: NilaSpacing.md),
                Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              const SizedBox(height: NilaSpacing.xl),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed:
                      isChecking || isAuthenticatingBiometrically
                          ? null
                          : _unlock,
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
                  child: isChecking
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      :  Text(
                          'Unlock NILA',
                          style: NilaTextStyles.button,
                        ),
                ),
              ),

              if (biometricAvailable) ...[
                const SizedBox(height: NilaSpacing.md),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed:
                        isAuthenticatingBiometrically || isChecking
                            ? null
                            : _authenticateWithBiometric,
                    icon: isAuthenticatingBiometrically
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.fingerprint,
                            size: 28,
                          ),
                    label: Text(
                      isAuthenticatingBiometrically
                          ? 'Checking biometric...'
                          : 'Use fingerprint',
                      style: NilaTextStyles.button,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: NilaColors.textPrimary,
                      side:  BorderSide(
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
              ],

              const SizedBox(height: NilaSpacing.xl),

               Text(
                'Your private space stays yours.',
                style: NilaTextStyles.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}