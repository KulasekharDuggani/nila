import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'services/nila_identity_service.dart';
import 'services/nila_username_service.dart';
import 'username_setup_screen.dart';

class NilaAccountScreen extends StatefulWidget {
  const NilaAccountScreen({super.key});

  @override
  State<NilaAccountScreen> createState() => _NilaAccountScreenState();
}

class _NilaAccountScreenState extends State<NilaAccountScreen> {
  final NilaIdentityService _identityService =
      NilaIdentityService();

  final NilaUsernameService _usernameService =
      NilaUsernameService();

  String? _nilaId;
  String? _username;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  Future<void> _loadAccount() async {
    final nilaId =
        await _identityService.getOrCreateNilaId();

    final username =
        await _usernameService.getUsername();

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
              padding: const EdgeInsets.all(
                NilaSpacing.lg,
              ),
              children: [
                const SizedBox(height: NilaSpacing.md),

                const Text(
                  'Your NILA identity',
                  style: NilaTextStyles.greeting,
                ),

                const SizedBox(height: NilaSpacing.sm),

                const Text(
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
                  value: _username == null
                      ? 'Not set'
                      : '@$_username',
                  icon: Icons.alternate_email,
                ),

                const SizedBox(height: NilaSpacing.lg),

                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _openUsernameSetup,
                    icon: const Icon(
                      Icons.edit_outlined,
                    ),
                    label: Text(
                      _username == null
                          ? 'Choose Username'
                          : 'Change Username',
                      style: NilaTextStyles.button,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          NilaColors.primaryBlue,
                      foregroundColor:
                          NilaColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          NilaSpacing.buttonRadius,
                        ),
                      ),
                    ),
                  ),
                ),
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
      padding: const EdgeInsets.all(
        NilaSpacing.md,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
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
              crossAxisAlignment:
                  CrossAxisAlignment.start,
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