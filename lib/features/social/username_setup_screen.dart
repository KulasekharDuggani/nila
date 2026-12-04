import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'services/nila_username_service.dart';
import '../../core/security/nila_auth_service.dart';
import '../../core/security/nila_profile_service.dart';

class UsernameSetupScreen extends StatefulWidget {
  const UsernameSetupScreen({super.key});

  @override
  State<UsernameSetupScreen> createState() => _UsernameSetupScreenState();
}

class _UsernameSetupScreenState extends State<UsernameSetupScreen> {
  final TextEditingController _usernameController = TextEditingController();

  final NilaUsernameService _usernameService = NilaUsernameService();

  final NilaProfileService _profileService = NilaProfileService.instance;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  bool _isValidUsername(String username) {
    final regex = RegExp(r'^[a-z0-9_]{3,20}$');

    return regex.hasMatch(username);
  }

  Future<void> _saveUsername() async {
    final username = _usernameController.text.trim().toLowerCase();

    _usernameController.text = username;

    setState(() {
      _errorMessage = null;
    });

    if (!_isValidUsername(username)) {
      setState(() {
        _errorMessage =
            'Use 3–20 characters: lowercase letters, numbers, or _.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      if (NilaAuthService.instance.isSignedIn) {
        await _profileService.updateProfile(username: username);
      }

      await _usernameService.saveUsername(username);

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(username);
    } on PostgrestException catch (error) {
      debugPrint('NILA username update error: $error');

      if (!mounted) {
        return;
      }

      final isDuplicateUsername =
          error.code == '23505' &&
          error.message.toLowerCase().contains('username');

      setState(() {
        _errorMessage = isDuplicateUsername
            ? 'This username is already taken. Please try another one.'
            : (error.message.isNotEmpty
                  ? error.message
                  : 'Unable to update username right now.');
      });
    } catch (error) {
      debugPrint('NILA username update error: $error');

      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = 'Unable to save username. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(title: const Text('NILA Username')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(NilaSpacing.lg),
          children: [
            const SizedBox(height: NilaSpacing.lg),

            Text('Choose your NILA username', style: NilaTextStyles.greeting),

            const SizedBox(height: NilaSpacing.sm),

            Text(
              'Your username helps people find you on NILA.',
              style: NilaTextStyles.body,
            ),

            const SizedBox(height: NilaSpacing.xl),

            TextField(
              controller: _usernameController,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              maxLength: 20,
              onSubmitted: (_) => _saveUsername(),
              decoration: InputDecoration(
                prefixText: '@',
                hintText: 'username',
                filled: true,
                fillColor: NilaColors.surface,
                counterText: '',
                errorText: _errorMessage,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NilaSpacing.inputRadius),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: NilaSpacing.lg),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveUsername,
                style: ElevatedButton.styleFrom(
                  backgroundColor: NilaColors.primaryBlue,
                  foregroundColor: NilaColors.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      NilaSpacing.buttonRadius,
                    ),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Save Username', style: NilaTextStyles.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
