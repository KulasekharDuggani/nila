import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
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

  String? errorMessage;
  bool isChecking = false;
  bool obscurePin = true;

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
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

    final isCorrect = await secureStorage.verifyPin(pin);

    if (!mounted) {
      return;
    }

    setState(() {
      isChecking = false;
    });

    if (isCorrect) {
      debugPrint('PIN verified successfully.');
      widget.onUnlocked?.call();
      return;
    }

    setState(() {
      errorMessage = 'Incorrect PIN. Please try again.';
      pinController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(NilaSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: NilaColors.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline,
                  color: NilaColors.primaryBlue,
                  size: 34,
                ),
              ),

              const SizedBox(height: NilaSpacing.xl),

              const Text(
                'Welcome back.',
                style: NilaTextStyles.greeting,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: NilaSpacing.md),

              const Text(
                'Enter your NILA PIN to continue.',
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
                style: const TextStyle(
                  color: NilaColors.textPrimary,
                  fontSize: 24,
                  letterSpacing: 10,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  hintStyle: const TextStyle(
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
                    borderSide: const BorderSide(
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
                  onPressed: isChecking ? null : _unlock,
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
                      : const Text(
                          'Unlock NILA',
                          style: NilaTextStyles.button,
                        ),
                ),
              ),

              const Spacer(),

              const Text(
                'Your private space stays yours.',
                style: NilaTextStyles.caption,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: NilaSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}