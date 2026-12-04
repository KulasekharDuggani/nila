import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../core/security/biometric_account_service.dart';
import '../../core/security/nila_auth_service.dart';

class BiometricSettingsScreen extends StatefulWidget {
  const BiometricSettingsScreen({super.key});

  @override
  State<BiometricSettingsScreen> createState() =>
      _BiometricSettingsScreenState();
}

class _BiometricSettingsScreenState extends State<BiometricSettingsScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final NilaAuthService _authService = NilaAuthService.instance;
  final BiometricAccountService _biometricService =
      BiometricAccountService.instance;

  bool _isLoading = true;
  bool _isUpdating = false;
  bool _deviceSupportsBiometric = false;
  BiometricLinkedAccount? _linkedAccount;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    bool supported = false;
    try {
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      if (isDeviceSupported) {
        final enrolled = await _localAuth.getAvailableBiometrics();
        supported = enrolled.isNotEmpty;
      }
    } catch (_) {
      supported = false;
    }

    final linked = await _biometricService.getLinkedAccount();

    if (!mounted) {
      return;
    }

    setState(() {
      _deviceSupportsBiometric = supported;
      _linkedAccount = linked;
      _isLoading = false;
    });
  }

  Future<String?> _askPasswordForVerification(String email) async {
    final controller = TextEditingController();
    bool obscure = true;
    String? dialogError;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: NilaColors.surfaceElevated,
              title:  Text(
                'Confirm your password',
                style: TextStyle(color: NilaColors.textPrimary),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verify the password for $email before linking biometric login to this account.',
                    style: NilaTextStyles.body,
                  ),
                  const SizedBox(height: NilaSpacing.md),
                  TextField(
                    controller: controller,
                    obscureText: obscure,
                    style:  TextStyle(color: NilaColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      filled: true,
                      fillColor: NilaColors.surface,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setDialogState(() {
                            obscure = !obscure;
                          });
                        },
                        icon: Icon(
                          obscure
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
                    ),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: NilaSpacing.sm),
                    Text(
                      dialogError!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final password = controller.text;
                    if (password.length < 6) {
                      setDialogState(() {
                        dialogError = 'Enter your account password.';
                      });
                      return;
                    }
                    Navigator.of(dialogContext).pop(password);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NilaColors.primaryBlue,
                    foregroundColor: NilaColors.textPrimary,
                  ),
                  child: const Text('Verify'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
    return result;
  }

  Future<void> _toggleBiometric(bool enable) async {
    final user = _authService.currentUser;
    final email = user?.email;

    if (user == null || email == null || email.isEmpty) {
      setState(() {
        _statusMessage = 'Sign in with your account first to link biometrics.';
      });
      return;
    }

    if (!_deviceSupportsBiometric) {
      setState(() {
        _statusMessage =
            'No fingerprint or biometric is enrolled on this device.';
      });
      return;
    }

    setState(() {
      _isUpdating = true;
      _statusMessage = null;
    });

    try {
      if (enable) {
        if (_linkedAccount != null && _linkedAccount!.userId != user.id) {
          setState(() {
            _statusMessage =
                'Biometric login on this device is already linked to ${_linkedAccount!.maskedEmail}.';
          });
          return;
        }

        String? password = _authService.sessionPassword;
        if (password == null || password.isEmpty) {
          password = await _askPasswordForVerification(email);
          if (password == null) {
            return;
          }
          // Verify the entered password belongs to this signed-in account.
          await _authService.signIn(email: email, password: password);
        }

        final verified = await _localAuth.authenticate(
          localizedReason:
              'Scan your fingerprint to link biometric login to $email',
          biometricOnly: true,
          persistAcrossBackgrounding: true,
        );

        if (!verified) {
          setState(() {
            _statusMessage = 'Fingerprint verification was cancelled.';
          });
          return;
        }

        await _biometricService.linkAccount(
          userId: user.id,
          email: email,
          password: password,
        );

        await _loadState();
        if (!mounted) return;
        setState(() {
          _statusMessage = 'Biometric login linked to $email.';
        });
      } else {
        final verified = await _localAuth.authenticate(
          localizedReason:
              'Verify your fingerprint to unlink biometric login from $email',
          biometricOnly: true,
          persistAcrossBackgrounding: true,
        );

        if (!verified) {
          setState(() {
            _statusMessage = 'Fingerprint verification was cancelled.';
          });
          return;
        }

        await _biometricService.unlinkAccount(userId: user.id);
        await _loadState();
        if (!mounted) return;
        setState(() {
          _statusMessage = 'Biometric login removed from this account.';
        });
      }
    } on LocalAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Biometric error: ${error.description ?? error.code.name}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Unable to update biometric login: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final currentUserId = user?.id;
    final currentEmail = user?.email ?? 'Not signed in';

    final bool linkedToCurrentUser = currentUserId != null &&
        _linkedAccount != null &&
        _linkedAccount!.userId == currentUserId;
    final bool linkedToAnotherUser = currentUserId != null &&
        _linkedAccount != null &&
        _linkedAccount!.userId != currentUserId;

    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Biometric Login'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(NilaSpacing.lg),
              children: [
                 Text(
                  'Account-bound fingerprint login',
                  style: NilaTextStyles.greeting,
                ),
                const SizedBox(height: NilaSpacing.sm),
                 Text(
                  'Your fingerprint is linked strictly to your own NILA account on this device and cannot be used to sign into another person\'s account.',
                  style: NilaTextStyles.body,
                ),
                const SizedBox(height: NilaSpacing.xl),
                Container(
                  padding: const EdgeInsets.all(NilaSpacing.md),
                  decoration: BoxDecoration(
                    color: NilaColors.surface,
                    borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
                  ),
                  child: Row(
                    children: [
                       Icon(
                        Icons.verified_user_outlined,
                        color: NilaColors.blueSoft,
                      ),
                      const SizedBox(width: NilaSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Text(
                              'Signed-in Account',
                              style: NilaTextStyles.caption,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              currentEmail,
                              style: NilaTextStyles.sectionTitle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: NilaSpacing.md),
                Container(
                  decoration: BoxDecoration(
                    color: NilaColors.surface,
                    borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
                  ),
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: NilaSpacing.md,
                      vertical: NilaSpacing.xs,
                    ),
                    secondary: Icon(
                      Icons.fingerprint,
                      size: 28,
                      color: linkedToCurrentUser
                          ? NilaColors.safetyGreen
                          : NilaColors.primaryBlue,
                    ),
                    title:  Text(
                      'Enable biometric login',
                      style: NilaTextStyles.sectionTitle,
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        linkedToAnotherUser
                            ? 'Linked to another account (${_linkedAccount!.maskedEmail}).'
                            : !_deviceSupportsBiometric
                                ? 'No biometric enrolled on this device.'
                                : linkedToCurrentUser
                                    ? 'Enabled for this account.'
                                    : 'Save your fingerprint login for this account.',
                        style: NilaTextStyles.caption,
                      ),
                    ),
                    value: linkedToCurrentUser,
                    onChanged: (_isUpdating ||
                            linkedToAnotherUser ||
                            !_deviceSupportsBiometric ||
                            user == null)
                        ? null
                        : _toggleBiometric,
                  ),
                ),
                if (linkedToAnotherUser) ...[
                  const SizedBox(height: NilaSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(NilaSpacing.md),
                    decoration: BoxDecoration(
                      color: NilaColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(
                        NilaSpacing.cardRadius,
                      ),
                    ),
                    child:  Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lock_outline, color: Colors.amberAccent),
                        SizedBox(width: NilaSpacing.md),
                        Expanded(
                          child: Text(
                            'Biometric login on this device belongs to another NILA account. Sign in to that account to disable it before linking a different account.',
                            style: NilaTextStyles.body,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_statusMessage != null) ...[
                  const SizedBox(height: NilaSpacing.md),
                  Text(
                    _statusMessage!,
                    style: TextStyle(
                      color: linkedToCurrentUser
                          ? NilaColors.safetyGreen
                          : NilaColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
