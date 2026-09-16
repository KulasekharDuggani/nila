import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'models/nila_privacy_settings.dart';
import 'services/nila_privacy_settings_service.dart';

class NilaPrivacySettingsScreen extends StatefulWidget {
  const NilaPrivacySettingsScreen({super.key});

  @override
  State<NilaPrivacySettingsScreen> createState() =>
      _NilaPrivacySettingsScreenState();
}

class _NilaPrivacySettingsScreenState
    extends State<NilaPrivacySettingsScreen> {
  final NilaPrivacySettingsService _service =
      NilaPrivacySettingsService();

  NilaPrivacySettings _settings =
      const NilaPrivacySettings();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _service.getSettings();

    if (!mounted) {
      return;
    }

    setState(() {
      _settings = settings;
      _isLoading = false;
    });
  }

  Future<void> _updateSettings(
    NilaPrivacySettings settings,
  ) async {
    setState(() {
      _settings = settings;
    });

    await _service.saveSettings(settings);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Privacy & Discoverability'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(
                NilaSpacing.md,
                NilaSpacing.md,
                NilaSpacing.md,
                100,
              ),
              children: [
                const Text(
                  'Control who can find and connect with you.',
                  style: NilaTextStyles.body,
                ),

                const SizedBox(height: NilaSpacing.lg),

                _PrivacySwitchTile(
                  icon: Icons.visibility_outlined,
                  title: 'Discoverable',
                  subtitle:
                      'Allow your NILA profile to appear in suggestions.',
                  value: _settings.discoverable,
                  onChanged: (value) {
                    _updateSettings(
                      _settings.copyWith(
                        discoverable: value,
                      ),
                    );
                  },
                ),

                _PrivacySwitchTile(
                  icon: Icons.contacts_outlined,
                  title: 'Contact Discovery',
                  subtitle:
                      'Allow discovery through contacts.',
                  value: _settings.contactDiscovery,
                  onChanged: (value) {
                    _updateSettings(
                      _settings.copyWith(
                        contactDiscovery: value,
                      ),
                    );
                  },
                ),

                _PrivacySwitchTile(
                  icon: Icons.alternate_email,
                  title: 'Username Search',
                  subtitle:
                      'Allow people to find you by username.',
                  value: _settings.searchableByUsername,
                  onChanged: (value) {
                    _updateSettings(
                      _settings.copyWith(
                        searchableByUsername: value,
                      ),
                    );
                  },
                ),

                _PrivacySwitchTile(
                  icon: Icons.person_add_alt_1_outlined,
                  title: 'Connection Requests',
                  subtitle:
                      'Allow people to send you connection requests.',
                  value: _settings.allowConnectionRequests,
                  onChanged: (value) {
                    _updateSettings(
                      _settings.copyWith(
                        allowConnectionRequests: value,
                      ),
                    );
                  },
                ),

                const SizedBox(height: NilaSpacing.lg),

                Container(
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
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        color: NilaColors.safetyGreen,
                      ),
                      const SizedBox(
                        width: NilaSpacing.md,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Protected Account',
                              style:
                                  NilaTextStyles.sectionTitle,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _settings.protectedAccount
                                  ? 'Extra privacy protection is enabled.'
                                  : 'Protected account status is managed by NILA.',
                              style:
                                  NilaTextStyles.body,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _PrivacySwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrivacySwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: NilaSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NilaSpacing.md,
          vertical: NilaSpacing.xs,
        ),
        secondary: Icon(
          icon,
          color: NilaColors.blueSoft,
        ),
        title: Text(
          title,
          style: NilaTextStyles.sectionTitle,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: NilaTextStyles.caption,
          ),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
