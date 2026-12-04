import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../core/security/nila_auth_service.dart';
import '../../core/security/nila_profile_service.dart';
import 'services/nila_identity_service.dart';
import 'services/nila_username_service.dart';
import 'username_setup_screen.dart';

class NilaAccountScreen extends StatefulWidget {
  const NilaAccountScreen({super.key});

  @override
  State<NilaAccountScreen> createState() => _NilaAccountScreenState();
}

class _NilaAccountScreenState extends State<NilaAccountScreen> {
  final NilaIdentityService _identityService = NilaIdentityService();
  final NilaUsernameService _usernameService = NilaUsernameService();
  final NilaAuthService _authService = NilaAuthService.instance;

  String? _nilaId;
  String? _username;
  bool _isLoading = true;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  Future<void> _loadAccount() async {
    String nilaId = await _identityService.getOrCreateNilaId();
    String? username = await _usernameService.getUsername();

    if (_authService.isSignedIn) {
      try {
        final cloudProfile =
            await NilaProfileService.instance.getCurrentProfile();
        if (cloudProfile != null) {
          final cloudNilaId = cloudProfile['nila_id'] as String?;
          final cloudUsername = cloudProfile['username'] as String?;
          if (cloudNilaId != null && cloudNilaId.trim().isNotEmpty) {
            nilaId = cloudNilaId.trim();
            await _identityService.saveNilaId(nilaId);
          }
          if (cloudUsername != null && cloudUsername.trim().isNotEmpty) {
            username = cloudUsername.trim();
            await _usernameService.saveUsername(username);
          }
        }
      } catch (_) {
        // Keep local values when offline.
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _nilaId = nilaId;
      _username = username;
      _isLoading = false;
    });
  }

  Future<void> _openUsernameSetup() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const UsernameSetupScreen(),
      ),
    );

    if (result != null && mounted) {
      await _loadAccount();
    }
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: NilaColors.surfaceElevated,
          title:  Text(
            'Sign Out',
            style: TextStyle(color: NilaColors.textPrimary),
          ),
          content:  Text(
            'Are you sure you want to sign out of your NILA account? You can sign back in at any time.',
            style: TextStyle(color: NilaColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (shouldSignOut != true || !mounted) {
      return;
    }

    setState(() {
      _isSigningOut = true;
    });

    try {
      await _authService.signOut();
      if (!mounted) return;
      setState(() {
        _isSigningOut = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed out of cloud account.')),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to sign out: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('NILA Account'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(NilaSpacing.lg),
              children: [
                const SizedBox(height: NilaSpacing.md),
                 Text(
                  'Your NILA identity',
                  style: NilaTextStyles.greeting,
                ),
                const SizedBox(height: NilaSpacing.sm),
                 Text(
                  'Your NILA ID is your permanent identity. '
                  'Your username can be changed later.',
                  style: NilaTextStyles.body,
                ),
                const SizedBox(height: NilaSpacing.xl),
                _IdentityCard(
                  title: 'NILA ID',
                  value: _nilaId ?? 'Not available',
                  icon: Icons.fingerprint,
                ),
                const SizedBox(height: NilaSpacing.md),
                _IdentityCard(
                  title: 'Username',
                  value: _username == null ? 'Not set' : '@$_username',
                  icon: Icons.alternate_email,
                ),
                const SizedBox(height: NilaSpacing.lg),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _openUsernameSetup,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(
                      _username == null
                          ? 'Choose Username'
                          : 'Change Username',
                      style: NilaTextStyles.button,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NilaColors.primaryBlue,
                      foregroundColor: NilaColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          NilaSpacing.buttonRadius,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_authService.isSignedIn) ...[
                  const SizedBox(height: NilaSpacing.xl),
                   Divider(color: NilaColors.surfaceElevated),
                  const SizedBox(height: NilaSpacing.md),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _isSigningOut ? null : _confirmSignOut,
                      icon: _isSigningOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.logout_rounded,
                              color: Colors.redAccent,
                            ),
                      label: Text(
                        _isSigningOut ? 'Signing out...' : 'Sign Out',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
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
    );
  }
}

class _IdentityCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _IdentityCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(NilaSpacing.md),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: NilaColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: NilaColors.blueSoft,
            ),
          ),
          const SizedBox(width: NilaSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: NilaTextStyles.caption,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: NilaTextStyles.sectionTitle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}