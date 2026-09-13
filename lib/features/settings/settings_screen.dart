import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../onboarding/state/onboarding_controller.dart';
import 'assistant_identity_settings_screen.dart';
import 'settings_placeholder_screen.dart';
import 'widgets/settings_section.dart';
import 'widgets/settings_tile.dart';

class SettingsScreen extends StatefulWidget {
  final OnboardingController controller;
  final VoidCallback? onSettingsChanged;
  

  const SettingsScreen({
    super.key,
    required this.controller,
    this.onSettingsChanged
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _openIdentity() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AssistantIdentitySettingsScreen(
          controller: widget.controller,
        ),
      ),
    );

    if (changed == true && mounted) {
      setState(() {});
      widget.onSettingsChanged?.call();
    }
  }

  void _openPlaceholder({
    required String title,
    required String description,
    required IconData icon,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsPlaceholderScreen(
          title: title,
          description: description,
          icon: icon,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.controller.data.identity.name.trim();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        NilaSpacing.md,
        NilaSpacing.md,
        NilaSpacing.md,
        100,
      ),
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                NilaColors.primaryBlue.withValues(alpha: 0.18),
                NilaColors.surface,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: NilaColors.primaryBlue.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: NilaColors.primaryBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.settings_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Settings',
                      style: NilaTextStyles.appTitle.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name.isEmpty
                          ? 'Customize your NILA experience'
                          : 'Customize how $name works for you',
                      style: NilaTextStyles.caption.copyWith(
                        color: NilaColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: NilaSpacing.lg),

        // Assistant
        SettingsSection(
          title: 'ASSISTANT',
          children: [
            SettingsTile(
              icon: Icons.badge_outlined,
              title: 'Assistant Identity',
              subtitle: name.isEmpty
                  ? 'Name, pronunciation and personality'
                  : '${widget.controller.data.identity.pronunciation.isEmpty ? name : widget.controller.data.identity.pronunciation} • ${widget.controller.data.identity.personality}',
              onTap: _openIdentity,
            ),
            SettingsTile(
              icon: Icons.record_voice_over_outlined,
              title: 'Voice',
              subtitle: 'Voice, language and speaking preferences',
              onTap: () {
                _openPlaceholder(
                  title: 'Voice',
                  description:
                      'Voice controls will be built here, including language, speech rate and voice preferences.',
                  icon: Icons.record_voice_over_outlined,
                );
              },
            ),
          ],
        ),

        // Personal
        SettingsSection(
          title: 'PERSONAL',
          children: [
            SettingsTile(
              icon: Icons.memory_outlined,
              title: 'Memory',
              subtitle: 'Personal memories and conversation history',
              onTap: () {
                _openPlaceholder(
                  title: 'Memory',
                  description:
                      'Memory management will be built here.',
                  icon: Icons.memory_outlined,
                );
              },
            ),
            SettingsTile(
              icon: Icons.nights_stay_outlined,
              title: 'Dreams',
              subtitle: 'Dream diary and dream preferences',
              onTap: () {
                _openPlaceholder(
                  title: 'Dreams',
                  description:
                      'Dream features and preferences will be built here.',
                  icon: Icons.nights_stay_outlined,
                );
              },
            ),
            SettingsTile(
              icon: Icons.alarm_outlined,
              title: 'Reminders & Utilities',
              subtitle: 'Reminders and everyday utilities',
              onTap: () {
                _openPlaceholder(
                  title: 'Reminders & Utilities',
                  description:
                      'Reminders and utility preferences will be built here.',
                  icon: Icons.alarm_outlined,
                );
              },
            ),
          ],
        ),

        // Communication
        SettingsSection(
          title: 'COMMUNICATION',
          children: [
            SettingsTile(
              icon: Icons.schedule_send_outlined,
              title: 'Messaging',
              subtitle: 'Message delay sender and messaging tools',
              onTap: () {
                _openPlaceholder(
                  title: 'Messaging',
                  description:
                      'Message delay sender and messaging features will be built here.',
                  icon: Icons.schedule_send_outlined,
                );
              },
            ),
          ],
        ),

        // Privacy
        SettingsSection(
          title: 'PRIVACY & SECURITY',
          children: [
            SettingsTile(
              icon: Icons.location_on_outlined,
              title: 'Location',
              subtitle: 'Location access and live location',
              onTap: () {
                _openPlaceholder(
                  title: 'Location',
                  description:
                      'Location permissions and live location features will be built here.',
                  icon: Icons.location_on_outlined,
                );
              },
            ),
            SettingsTile(
              icon: Icons.shield_outlined,
              title: 'Privacy & Security',
              subtitle: 'App protection and data controls',
              onTap: () {
                _openPlaceholder(
                  title: 'Privacy & Security',
                  description:
                      'Privacy, security and data controls will be built here.',
                  icon: Icons.shield_outlined,
                );
              },
            ),
          ],
        ),

        // AI
        SettingsSection(
          title: 'AI',
          children: [
            SettingsTile(
              icon: Icons.auto_awesome_outlined,
              title: 'AI Assistant',
              subtitle: 'AI behaviour and integration',
              onTap: () {
                _openPlaceholder(
                  title: 'AI Assistant',
                  description:
                      'AI integration preferences will be built here.',
                  icon: Icons.auto_awesome_outlined,
                );
              },
            ),
            SettingsTile(
              icon: Icons.tune_outlined,
              title: 'AI Preferences',
              subtitle: 'Control how AI responds',
              onTap: () {
                _openPlaceholder(
                  title: 'AI Preferences',
                  description:
                      'AI response preferences will be built here.',
                  icon: Icons.tune_outlined,
                );
              },
            ),
            SettingsTile(
              icon: Icons.analytics_outlined,
              title: 'AI Usage',
              subtitle: 'AI usage information',
              onTap: () {
                _openPlaceholder(
                  title: 'AI Usage',
                  description:
                      'AI usage information will be built here.',
                  icon: Icons.analytics_outlined,
                );
              },
            ),
          ],
        ),

        // Appearance
        SettingsSection(
          title: 'APPEARANCE',
          children: [
            SettingsTile(
              icon: Icons.palette_outlined,
              title: 'Appearance',
              subtitle: 'Theme and interface preferences',
              onTap: () {
                _openPlaceholder(
                  title: 'Appearance',
                  description:
                      'Theme and interface customization will be built here.',
                  icon: Icons.palette_outlined,
                );
              },
            ),
          ],
        ),

        // NILA
        SettingsSection(
          title: 'NILA',
          children: [
            SettingsTile(
              icon: Icons.info_outline_rounded,
              title: 'About NILA',
              subtitle: 'Version, information and help',
              onTap: () {
                _openPlaceholder(
                  title: 'About NILA',
                  description:
                      'NILA information, version details and help will be built here.',
                  icon: Icons.info_outline_rounded,
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}