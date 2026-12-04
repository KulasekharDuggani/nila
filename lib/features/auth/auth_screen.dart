import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../app/widgets/nila_logo.dart';
import '../../core/security/biometric_account_service.dart';
import '../../core/security/nila_auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final NilaAuthService authService = NilaAuthService.instance;
  final BiometricAccountService biometricService =
      BiometricAccountService.instance;
  final LocalAuthentication localAuth = LocalAuthentication();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isSignIn = true;
  bool obscurePassword = true;
  bool isLoading = false;
  bool isBiometricLoading = false;
  bool registerFingerprint = true;
  bool deviceSupportsBiometrics = false;
  BiometricLinkedAccount? linkedAccount;

  String? errorMessage;
  String? successMessage;

  @override
  void initState() {
    super.initState();
    // Load device/link capability without triggering any biometric prompt automatically.
    _loadBiometricStatus();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadBiometricStatus() async {
    bool supported = false;
    try {
      final isDeviceSupported = await localAuth.isDeviceSupported();
      if (isDeviceSupported) {
        final enrolled = await localAuth.getAvailableBiometrics();
        supported = enrolled.isNotEmpty;
      }
    } catch (_) {
      supported = false;
    }

    final linked = await biometricService.getLinkedAccount();

    if (!mounted) {
      return;
    }

    setState(() {
      deviceSupportsBiometrics = supported;
      linkedAccount = linked;
      registerFingerprint = supported && linked == null;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final email = emailController.text.trim();
    final password = passwordController.text;

    setState(() {
      errorMessage = null;
      successMessage = null;
    });

    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        errorMessage = 'Please enter a valid email address.';
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        errorMessage = 'Password must be at least 6 characters.';
      });
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isSignIn) {
        final response = await authService.signIn(
          email: email,
          password: password,
        );

        if (response.user == null) {
          throw Exception('Sign in did not return a user.');
        }

        if (!mounted) {
          return;
        }

        setState(() {
          successMessage = 'Signed in successfully.';
        });
      } else {
        bool fingerprintVerifiedForRegistration = false;

        if (registerFingerprint) {
          final existing = await biometricService.getLinkedAccount();
          if (existing != null &&
              existing.email.toLowerCase() != email.toLowerCase()) {
            setState(() {
              errorMessage =
                  'This device\'s biometric is already linked to ${existing.maskedEmail}. Disable fingerprint registration or sign into that account to unlink it first.';
            });
            return;
          }

          if (!deviceSupportsBiometrics) {
            setState(() {
              errorMessage =
                  'No fingerprint or biometric is enrolled on this device.';
            });
            return;
          }

          fingerprintVerifiedForRegistration = await localAuth.authenticate(
            localizedReason:
                'Scan your fingerprint to register it with your NILA account',
            biometricOnly: true,
            persistAcrossBackgrounding: true,
          );

          if (!fingerprintVerifiedForRegistration) {
            if (!mounted) return;
            setState(() {
              errorMessage =
                  'Fingerprint recognition was cancelled. Verify your fingerprint to register with biometric.';
            });
            return;
          }
        }

        final response = await authService.signUp(
          email: email,
          password: password,
        );

        final createdUser = response.user;
        if (createdUser == null) {
          throw Exception('Account creation failed.');
        }

        if (fingerprintVerifiedForRegistration) {
          await biometricService.linkAccount(
            userId: createdUser.id,
            email: email,
            password: password,
          );
        }

        if (!mounted) {
          return;
        }

        if (response.session == null) {
          setState(() {
            successMessage = fingerprintVerifiedForRegistration
                ? 'Account created and fingerprint registered. Please check your email to confirm your account.'
                : 'Account created. Please check your email to confirm your account.';
          });
          await _loadBiometricStatus();
        } else {
          setState(() {
            successMessage = 'Account created successfully.';
          });
        }
      }
    } on LocalAuthException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        errorMessage =
            'Biometric verification failed: ${error.description ?? error.code.name}';
      });
    } catch (error) {
      debugPrint('NILA authentication error: $error');

      if (!mounted) {
        return;
      }

      setState(() {
        errorMessage = _friendlyErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _loginWithBiometric() async {
    FocusScope.of(context).unfocus();

    setState(() {
      errorMessage = null;
      successMessage = null;
      isBiometricLoading = true;
    });

    try {
      final linked = await biometricService.getLinkedAccount();
      if (linked == null) {
        if (!mounted) return;
        setState(() {
          errorMessage =
              'No account is linked to biometric login on this device. Sign in with email and password, then enable biometric login in Settings.';
        });
        return;
      }

      final typedEmail = emailController.text.trim();
      if (typedEmail.isNotEmpty &&
          typedEmail.toLowerCase() != linked.email.toLowerCase()) {
        if (!mounted) return;
        setState(() {
          errorMessage =
              'Biometric login on this device is not linked to $typedEmail.';
        });
        return;
      }

      if (!deviceSupportsBiometrics) {
        if (!mounted) return;
        setState(() {
          errorMessage =
              'No fingerprint or biometric is enrolled on this device.';
        });
        return;
      }

      final didAuthenticate = await localAuth.authenticate(
        localizedReason:
            'Scan your fingerprint to log in to ${linked.maskedEmail}',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );

      if (!didAuthenticate) {
        return;
      }

      final response = await authService.signIn(
        email: linked.email,
        password: linked.password,
      );

      if (response.user == null || response.user!.id != linked.userId) {
        await authService.signOut();
        throw Exception('Account verification mismatch.');
      }
    } on LocalAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        errorMessage =
            'Biometric error: ${error.description ?? error.code.name}';
      });
    } catch (error) {
      debugPrint('NILA biometric login error: $error');
      if (!mounted) return;
      setState(() {
        errorMessage = _friendlyErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          isBiometricLoading = false;
        });
      }
    }
  }

  String _friendlyErrorMessage(Object error) {
    final message = error.toString();

    if (message.contains('Invalid login credentials')) {
      return 'Incorrect email or password.';
    }

    if (message.contains('User already registered')) {
      return 'An account with this email already exists.';
    }

    if (message.contains('Password should be at least')) {
      return 'Password must be at least 6 characters.';
    }

    if (message.contains('Email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }

    return 'Authentication error: ${error.toString()}';
  }

  void _toggleMode() {
    FocusScope.of(context).unfocus();

    setState(() {
      isSignIn = !isSignIn;
      errorMessage = null;
      successMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = isSignIn
        ? 'Welcome back.'
        : 'Create your\nNILA account.';

    final subtitle = isSignIn
        ? 'Sign in to continue to your private NILA space.'
        : 'Create an account to keep your NILA identity securely connected.';

    final bool busy = isLoading || isBiometricLoading;

    return Scaffold(
      backgroundColor: NilaColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(NilaSpacing.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (NilaSpacing.lg * 2),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: NilaSpacing.xl),
                      Row(
                        children: [
                          const NilaLogo(size: 36),
                          const SizedBox(width: NilaSpacing.sm),
                           Text('NILA', style: NilaTextStyles.appTitle),
                        ],
                      ),
                      const SizedBox(height: NilaSpacing.xl),
                      Text(title, style: NilaTextStyles.greeting),
                      const SizedBox(height: NilaSpacing.md),
                      Text(subtitle, style: NilaTextStyles.body),
                      const SizedBox(height: NilaSpacing.xl),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        style:  TextStyle(color: NilaColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Email',
                          labelStyle:  TextStyle(
                            color: NilaColors.textSecondary,
                          ),
                          filled: true,
                          fillColor: NilaColors.surface,
                          prefixIcon: const Icon(Icons.email_outlined),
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
                      const SizedBox(height: NilaSpacing.md),
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          if (!busy) {
                            _submit();
                          }
                        },
                        style:  TextStyle(color: NilaColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          labelStyle:  TextStyle(
                            color: NilaColors.textSecondary,
                          ),
                          filled: true,
                          fillColor: NilaColors.surface,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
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
                      if (!isSignIn) ...[
                        const SizedBox(height: NilaSpacing.md),
                        Container(
                          decoration: BoxDecoration(
                            color: NilaColors.surface,
                            borderRadius: BorderRadius.circular(
                              NilaSpacing.inputRadius,
                            ),
                          ),
                          child: SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: NilaSpacing.md,
                              vertical: 2,
                            ),
                            secondary:  Icon(
                              Icons.fingerprint,
                              color: NilaColors.safetyGreen,
                            ),
                            title:  Text(
                              'Register fingerprint',
                              style: NilaTextStyles.sectionTitle,
                            ),
                            subtitle: Text(
                              linkedAccount != null
                                  ? 'Biometric is already linked to ${linkedAccount!.maskedEmail}.'
                                  : deviceSupportsBiometrics
                                      ? 'Recognize and link your fingerprint to this new account.'
                                      : 'No biometric enrolled on this device.',
                              style: NilaTextStyles.caption,
                            ),
                            value: registerFingerprint &&
                                deviceSupportsBiometrics &&
                                linkedAccount == null,
                            onChanged: (busy ||
                                    !deviceSupportsBiometrics ||
                                    linkedAccount != null)
                                ? null
                                : (value) {
                                    setState(() {
                                      registerFingerprint = value;
                                    });
                                  },
                          ),
                        ),
                      ],
                      if (errorMessage != null) ...[
                        const SizedBox(height: NilaSpacing.md),
                        Text(
                          errorMessage!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 14,
                          ),
                        ),
                      ],
                      if (successMessage != null) ...[
                        const SizedBox(height: NilaSpacing.md),
                        Text(
                          successMessage!,
                          style:  TextStyle(
                            color: NilaColors.safetyGreen,
                            fontSize: 14,
                          ),
                        ),
                      ],
                      const SizedBox(height: NilaSpacing.xl),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: busy ? null : _submit,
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
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  isSignIn ? 'Sign In' : 'Create Account',
                                  style: NilaTextStyles.button,
                                ),
                        ),
                      ),
                      const SizedBox(height: NilaSpacing.lg),
                      Center(
                        child: TextButton(
                          onPressed: busy ? null : _toggleMode,
                          child: Text(
                            isSignIn
                                ? 'New to NILA? Create an account'
                                : 'Already have an account? Sign in',
                            style:  TextStyle(
                              color: NilaColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      if (isSignIn) ...[
                        const SizedBox(height: NilaSpacing.sm),
                        Center(
                          child: TextButton(
                            onPressed: busy ? null : _showPasswordReset,
                            child:  Text(
                              'Forgot password?',
                              style: TextStyle(
                                color: NilaColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: NilaSpacing.lg),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: OutlinedButton.icon(
                            onPressed: busy ? null : _loginWithBiometric,
                            icon: isBiometricLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.fingerprint, size: 26),
                            label: Text(
                              isBiometricLoading
                                  ? 'Checking biometric...'
                                  : 'Use biometric to login',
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
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showPasswordReset() async {
    final email = emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        errorMessage =
            'Enter your email address first.';
      });
      return;
    }

    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
        successMessage = null;
      });

      await authService.sendPasswordReset(
        email: email,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        successMessage =
            'Password reset email sent. Check your inbox.';
      });
    } catch (error) {
      debugPrint(
        'NILA password reset error: $error',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        errorMessage =
            'Unable to send the password reset email.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}