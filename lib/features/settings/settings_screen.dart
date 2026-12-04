import 'package:flutter/material.dart';

import '../../app/theme/nila_spacing.dart';
import '../../core/security/biometric_account_service.dart';
import '../../core/security/nila_auth_service.dart';
import '../../core/security/nila_profile_service.dart';
import '../dreams/dreams_screen.dart';
import '../messaging/scheduled_messages_screen.dart';
import '../onboarding/state/onboarding_controller.dart';
import '../profile/user_profile_screen.dart';
import '../profile/widgets/avatar_action_sheet.dart';
import '../reminders/reminders_screen.dart';
import 'assistant_identity_settings_screen.dart';
import 'biometric_settings_screen.dart';
import 'settings_detail_screen.dart';
import 'services/nila_profile_preferences_service.dart';
import 'widgets/nila_profile_card.dart';
import 'widgets/settings_section.dart';
import 'widgets/settings_tile.dart';
import '../security/memories/memories_screen.dart';
import '../social/nila_account_screen.dart';
import '../social/nila_privacy_settings_screen.dart';
import '../social/nila_connections_screen.dart';
import '../social/nila_referral_screen.dart';
import '../social/services/nila_identity_service.dart';
import '../social/services/nila_username_service.dart';

class SettingsScreen extends StatefulWidget {
  final OnboardingController controller;
  final VoidCallback? onSettingsChanged;

  const SettingsScreen({
    super.key,
    required this.controller,
    this.onSettingsChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final NilaIdentityService _identityService = NilaIdentityService();
  final NilaUsernameService _usernameService = NilaUsernameService();
  final NilaProfilePreferencesService _prefsService =
      NilaProfilePreferencesService.instance;

  String? _nilaId;
  String? _username;
  bool _biometricLinkedToMe = false;
  NilaProfilePreferences _profilePrefs = const NilaProfilePreferences();

  @override
  void initState() {
    super.initState();
    _loadProfileSummary();
  }

  String get _profileScopeKey =>
      NilaAuthService.instance.currentUser?.id ?? 'local_user';

  Future<void> _loadProfileSummary() async {
    final user = NilaAuthService.instance.currentUser;
    String? nilaId = await _identityService.getOrCreateNilaId();
    String? username = await _usernameService.getUsername();

    if (user != null) {
      try {
        final cloudProfile =
            await NilaProfileService.instance.getCurrentProfile();
        if (cloudProfile != null) {
          final cloudNilaId = cloudProfile['nila_id'] as String?;
          final cloudUsername = cloudProfile['username'] as String?;
          if (cloudNilaId != null && cloudNilaId.trim().isNotEmpty) {
            nilaId = cloudNilaId.trim();
          }
          if (cloudUsername != null && cloudUsername.trim().isNotEmpty) {
            username = cloudUsername.trim();
          }
        }
      } catch (_) {
        // Keep local values if offline or cloud profile is unavailable.
      }
    }

    final prefs = await _prefsService.load(_profileScopeKey);
    final biometricLinked = user != null
        ? await BiometricAccountService.instance.isLinkedToUser(user.id)
        : false;

    if (!mounted) {
      return;
    }

    setState(() {
      _nilaId = nilaId;
      _username = username;
      _profilePrefs = prefs;
      _biometricLinkedToMe = biometricLinked;
    });
  }

  Future<void> _openAvatarSheet() async {
    await showNilaAvatarActionsSheet(
      context: context,
      preferences: _profilePrefs,
      onImageSaved: (dataUri) async {
        await _prefsService.saveAvatarUrl(_profileScopeKey, dataUri);
        await _loadProfileSummary();
        widget.onSettingsChanged?.call();
      },
      onImageRemoved: () async {
        await _prefsService.saveAvatarUrl(_profileScopeKey, null);
        await _loadProfileSummary();
        widget.onSettingsChanged?.call();
      },
    );
  }

  Future<void> _openUserProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserProfileScreen(controller: widget.controller),
      ),
    );
    await _loadProfileSummary();
    widget.onSettingsChanged?.call();
  }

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

  Future<void> _openAccount() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NilaAccountScreen(),
      ),
    );
    await _loadProfileSummary();
  }

  Future<void> _openBiometrics() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BiometricSettingsScreen(),
      ),
    );
    await _loadProfileSummary();
  }

  Future<void> _openDetail(SettingsDetail detail) {
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SettingsDetailScreen(detail: detail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.controller.data.identity.name.trim();

    return ListView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.only(
        top: NilaSpacing.sm,
        bottom: NilaSpacing.xs,
      ),
      children: [
        NilaProfileCard(
          username: _username,
          nilaId: _nilaId,
          preferences: _profilePrefs,
          onAvatarTap: _openAvatarSheet,
          onCardTap: _openUserProfile,
        ),

        // Most frequently accessed: Assistant & AI
        SettingsSection(
          title: 'ASSISTANT & AI',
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
              onTap: () => _openDetail(SettingsDetail.voice),
            ),
            SettingsTile(
              icon: Icons.auto_awesome_outlined,
              title: 'AI Assistant',
              subtitle: 'AI behaviour and integration',
              onTap: () => _openDetail(SettingsDetail.aiAssistant),
            ),
            SettingsTile(
              icon: Icons.tune_outlined,
              title: 'AI Preferences',
              subtitle: 'Control how AI responds',
              onTap: () => _openDetail(SettingsDetail.aiPreferences),
            ),
            SettingsTile(
              icon: Icons.analytics_outlined,
              title: 'AI Usage',
              subtitle: 'AI usage information',
              onTap: () => _openDetail(SettingsDetail.aiUsage),
            ),
          ],
        ),

        // Daily personal tools
        SettingsSection(
          title: 'YOUR SPACE',
          children: [
            SettingsTile(
              icon: Icons.memory_outlined,
              title: 'Memory',
              subtitle: 'Personal memories and conversation history',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MemoriesScreen(),
                  ),
                );
              },
            ),
            SettingsTile(
              icon: Icons.nights_stay_outlined,
              title: 'Dreams',
              subtitle: 'Dream diary and dream preferences',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DreamsScreen()),
              ),
            ),
            SettingsTile(
              icon: Icons.alarm_outlined,
              title: 'Reminders & Utilities',
              subtitle: 'Reminders and everyday utilities',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RemindersScreen(),
                  ),
                );
              },
            ),
          ],
        ),

        // Social & Communication
        SettingsSection(
          title: 'SOCIAL & COMMUNICATION',
          children: [
            SettingsTile(
              icon: Icons.people_outline,
              title: 'Connections',
              subtitle: 'Manage your NILA connections',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NilaConnectionsScreen(),
                  ),
                );
              },
            ),
            SettingsTile(
              icon: Icons.schedule_send_outlined,
              title: 'Messaging',
              subtitle: 'Schedule messages and linked apps',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ScheduledMessagesScreen(),
                  ),
                );
              },
            ),
            SettingsTile(
              icon: Icons.qr_code_2_outlined,
              title: 'Referral & Invite',
              subtitle: 'Share your NILA referral code and QR',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NilaReferralScreen(),
                  ),
                );
              },
            ),
          ],
        ),

        // Account, Security & Privacy
        SettingsSection(
          title: 'ACCOUNT & SECURITY',
          children: [
            SettingsTile(
              icon: Icons.fingerprint,
              title: 'Biometric Login',
              subtitle: _biometricLinkedToMe
                  ? 'Linked to your account on this device'
                  : 'Link fingerprint login to this account',
              onTap: _openBiometrics,
            ),
            SettingsTile(
              icon: Icons.account_circle_outlined,
              title: 'NILA Account',
              subtitle: 'Your NILA ID, username and account management',
              onTap: _openAccount,
            ),
            SettingsTile(
              icon: Icons.security_outlined,
              title: 'Privacy & Security',
              subtitle: 'Control your privacy and account visibility',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NilaPrivacySettingsScreen(),
                  ),
                );
              },
            ),
            SettingsTile(
              icon: Icons.location_on_outlined,
              title: 'Location',
              subtitle: 'Location access and live location',
              onTap: () => _openDetail(SettingsDetail.location),
            ),
          ],
        ),

        // Low-frequency app preferences
        SettingsSection(
          title: 'APP & APPEARANCE',
          children: [
            SettingsTile(
              icon: Icons.palette_outlined,
              title: 'Appearance',
              subtitle: 'Theme and interface preferences',
              onTap: () => _openDetail(SettingsDetail.appearance),
            ),
            SettingsTile(
              icon: Icons.info_outline_rounded,
              title: 'About NILA',
              subtitle: 'Version, information and help',
              onTap: () => _openDetail(SettingsDetail.about),
            ),
          ],
        ),
      ],
    );
  }
}