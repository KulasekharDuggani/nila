import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../app/widgets/nila_user_avatar.dart';
import '../../core/security/biometric_account_service.dart';
import '../../core/security/nila_auth_service.dart';
import '../../core/security/nila_profile_service.dart';
import '../onboarding/state/onboarding_controller.dart';
import '../settings/biometric_settings_screen.dart';
import '../settings/services/nila_profile_preferences_service.dart';
import '../social/services/nila_identity_service.dart';
import '../social/services/nila_username_service.dart';
import '../social/username_setup_screen.dart';
import 'widgets/avatar_action_sheet.dart';

class UserProfileScreen extends StatefulWidget {
  final OnboardingController? controller;

  const UserProfileScreen({
    super.key,
    this.controller,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final NilaIdentityService _identityService = NilaIdentityService();
  final NilaUsernameService _usernameService = NilaUsernameService();
  final NilaProfilePreferencesService _prefsService =
      NilaProfilePreferencesService.instance;

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _biometricLinked = false;

  String? _nilaId;
  String? _username;
  String? _avatarUrl;
  NilaAvatarGender _selectedGender = NilaAvatarGender.neutral;
  DateTime? _dateOfBirth;

  String get _scopeKey =>
      NilaAuthService.instance.currentUser?.id ?? 'local_user';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = NilaAuthService.instance.currentUser;
    String nilaId = await _identityService.getOrCreateNilaId();
    String? username = await _usernameService.getUsername();
    String? cloudDisplayName;

    if (user != null) {
      try {
        final cloudProfile =
            await NilaProfileService.instance.getCurrentProfile();
        if (cloudProfile != null) {
          final cloudNilaId = cloudProfile['nila_id'] as String?;
          final cloudUsername = cloudProfile['username'] as String?;
          cloudDisplayName = cloudProfile['display_name'] as String?;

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
        // Keep local values when offline or unavailable.
      }
    }

    final prefs = await _prefsService.load(_scopeKey);
    final biometricLinked = user != null
        ? await BiometricAccountService.instance.isLinkedToUser(user.id)
        : false;

    if (!mounted) {
      return;
    }

    final resolvedFullName = (cloudDisplayName != null &&
            cloudDisplayName.trim().isNotEmpty)
        ? cloudDisplayName.trim()
        : (prefs.fullName ?? '');

    setState(() {
      _nilaId = nilaId;
      _username = username;
      _biometricLinked = biometricLinked;
      _selectedGender = prefs.gender;
      _dateOfBirth = prefs.dateOfBirth;
      _avatarUrl = prefs.avatarUrl;
      _fullNameController.text = resolvedFullName;
      _phoneController.text = prefs.phone ?? '';
      _locationController.text = prefs.location ?? '';
      _bioController.text = prefs.bio ?? '';
      _isLoading = false;
    });
  }

  NilaProfilePreferences get _previewPreferences => NilaProfilePreferences(
        gender: _selectedGender,
        avatarUrl: _avatarUrl,
        fullName: _fullNameController.text.trim().isEmpty
            ? null
            : _fullNameController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        dateOfBirth: _dateOfBirth,
        location: _locationController.text.trim().isEmpty
            ? null
            : _locationController.text.trim(),
        bio: _bioController.text.trim().isEmpty
            ? null
            : _bioController.text.trim(),
      );

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final initial = _dateOfBirth ?? DateTime(now.year - 22, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _dateOfBirth = picked;
      });
    }
  }

  Future<void> _openAvatarSheet() async {
    await showNilaAvatarActionsSheet(
      context: context,
      preferences: _previewPreferences,
      onImageSaved: (dataUri) async {
        await _prefsService.saveAvatarUrl(
          _scopeKey,
          dataUri,
        );
        if (!mounted) return;
        setState(() {
          _avatarUrl = dataUri;
        });
      },
      onImageRemoved: () async {
        await _prefsService.saveAvatarUrl(_scopeKey, null);
        if (!mounted) return;
        setState(() {
          _avatarUrl = null;
        });
      },
    );
  }

  Future<void> _openUsernameSetup() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const UsernameSetupScreen(),
      ),
    );
    if (result != null && mounted) {
      await _loadProfile();
    }
  }

  Future<void> _openBiometrics() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const BiometricSettingsScreen(),
      ),
    );
    await _loadProfile();
  }

  Future<void> _saveDetails() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
    });

    try {
      final prefsToSave = _previewPreferences;
      await _prefsService.saveAll(_scopeKey, prefsToSave);

      if (NilaAuthService.instance.isSignedIn &&
          prefsToSave.fullName != null) {
        try {
          await NilaProfileService.instance.updateProfile(
            displayName: prefsToSave.fullName,
          );
        } catch (_) {
          // Local personal details are still saved even if cloud sync fails.
        }
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile details saved.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String _memberSince(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) {
      return 'Not available';
    }
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) {
      return 'Not available';
    }
    return _formatDate(parsed.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final user = NilaAuthService.instance.currentUser;
    final email = user?.email ?? 'Not signed in';
    final isVerified = user?.emailConfirmedAt != null;
    final displayName = _fullNameController.text.trim();
    final headerTitle = displayName.isNotEmpty
        ? displayName
        : (_username != null && _username!.isNotEmpty
            ? '@$_username'
            : 'NILA User');
    final assistantName = widget.controller?.data.identity.name.trim() ?? '';
    final assistantPersonality =
        widget.controller?.data.identity.personality.trim() ?? '';

    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('User Profile'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                NilaSpacing.lg,
                NilaSpacing.md,
                NilaSpacing.lg,
                NilaSpacing.xl,
              ),
              children: [
                // Hero Summary
                Container(
                  padding: const EdgeInsets.all(NilaSpacing.lg),
                  decoration: BoxDecoration(
                    gradient:  LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        NilaColors.surfaceElevated,
                        NilaColors.surface,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: NilaColors.primaryBlue.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _openAvatarSheet,
                        child: NilaUserAvatar(
                          preferences: _previewPreferences,
                          size: 96,
                          showEditBadge: true,
                        ),
                      ),
                      const SizedBox(height: NilaSpacing.sm),
                      TextButton.icon(
                        onPressed: _openAvatarSheet,
                        icon: const Icon(
                          Icons.camera_alt_outlined,
                          size: 18,
                        ),
                        label: const Text('Capture or Upload Photo'),
                        style: TextButton.styleFrom(
                          foregroundColor: NilaColors.blueSoft,
                        ),
                      ),
                      const SizedBox(height: NilaSpacing.md),
                      Text(
                        headerTitle,
                        style: NilaTextStyles.greeting.copyWith(fontSize: 24),
                        textAlign: TextAlign.center,
                      ),
                      if (_username != null && _username!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '@$_username',
                          style: NilaTextStyles.body.copyWith(
                            color: NilaColors.blueSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: NilaSpacing.sm),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: _nilaId == null
                            ? null
                            : () {
                                Clipboard.setData(
                                  ClipboardData(text: _nilaId!),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('NILA ID copied.'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color:
                                NilaColors.primaryBlue.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _nilaId ?? 'NILA ID pending',
                                style: NilaTextStyles.caption.copyWith(
                                  color: NilaColors.blueSoft,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 6),
                               Icon(
                                Icons.copy_rounded,
                                size: 14,
                                color: NilaColors.blueSoft,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: NilaSpacing.lg),

                _SectionHeader(title: 'ACCOUNT DETAILS'),
                _DetailCard(
                  children: [
                    _InfoRow(
                      icon: Icons.alternate_email,
                      label: 'Username',
                      value: _username == null || _username!.isEmpty
                          ? 'Not set'
                          : '@$_username',
                      trailing: TextButton(
                        onPressed: _openUsernameSetup,
                        child: Text(
                          _username == null || _username!.isEmpty
                              ? 'Set'
                              : 'Edit',
                        ),
                      ),
                    ),
                     Divider(height: 1, color: NilaColors.surfaceElevated),
                    Padding(
                      padding: const EdgeInsets.all(NilaSpacing.md),
                      child: _ProfileField(
                        controller: _bioController,
                        label: 'Bio / About You',
                        icon: Icons.notes_outlined,
                        maxLines: 3,
                      ),
                    ),
                     Divider(height: 1, color: NilaColors.surfaceElevated),
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Member Since',
                      value: _memberSince(user?.createdAt),
                    ),
                    if (assistantName.isNotEmpty) ...[
                       Divider(
                        height: 1,
                        color: NilaColors.surfaceElevated,
                      ),
                      _InfoRow(
                        icon: Icons.auto_awesome_outlined,
                        label: 'AI Companion',
                        value: assistantPersonality.isEmpty
                            ? assistantName
                            : '$assistantName • $assistantPersonality',
                      ),
                    ],
                     Divider(height: 1, color: NilaColors.surfaceElevated),
                    _InfoRow(
                      icon: Icons.fingerprint,
                      label: 'Biometric Login',
                      value: _biometricLinked
                          ? 'Linked to this account'
                          : 'Not linked',
                      trailing: TextButton(
                        onPressed: _openBiometrics,
                        child: const Text('Manage'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: NilaSpacing.lg),

                _SectionHeader(title: 'PERSONAL DETAILS'),
                _DetailCard(
                  padding: const EdgeInsets.all(NilaSpacing.md),
                  children: [
                    _ProfileField(
                      controller: _fullNameController,
                      label: 'Full Name',
                      icon: Icons.person_outline,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: NilaSpacing.md),
                     Text(
                      'Gender',
                      style: NilaTextStyles.caption,
                    ),
                    const SizedBox(height: NilaSpacing.sm),
                    _GenderRadioSelector(
                      selected: _selectedGender,
                      onChanged: (gender) {
                        setState(() {
                          _selectedGender = gender;
                        });
                      },
                    ),
                    const SizedBox(height: NilaSpacing.md),
                    InkWell(
                      onTap: _pickDateOfBirth,
                      borderRadius: BorderRadius.circular(
                        NilaSpacing.inputRadius,
                      ),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Date of Birth',
                          filled: true,
                          fillColor: NilaColors.surfaceElevated,
                          prefixIcon: const Icon(Icons.cake_outlined),
                          suffixIcon: _dateOfBirth != null
                              ? IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _dateOfBirth = null;
                                    });
                                  },
                                  icon: const Icon(Icons.clear),
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              NilaSpacing.inputRadius,
                            ),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        child: Text(
                          _dateOfBirth == null
                              ? 'Select your birth date'
                              : _formatDate(_dateOfBirth!),
                          style: TextStyle(
                            color: _dateOfBirth == null
                                ? NilaColors.textMuted
                                : NilaColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: NilaSpacing.md),
                    _ProfileField(
                      controller: _phoneController,
                      label: 'Phone Number',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: NilaSpacing.md),
                    Container(
                      decoration: BoxDecoration(
                        color: NilaColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(
                          NilaSpacing.inputRadius,
                        ),
                      ),
                      child: _InfoRow(
                        icon: Icons.email_outlined,
                        label: 'Email Address',
                        value: email,
                        trailing: user == null
                            ? null
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: (isVerified
                                          ? NilaColors.safetyGreen
                                          : Colors.amberAccent)
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isVerified ? 'Verified' : 'Pending',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isVerified
                                        ? NilaColors.safetyGreen
                                        : Colors.amberAccent,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: NilaSpacing.md),
                    _ProfileField(
                      controller: _locationController,
                      label: 'Location / City',
                      icon: Icons.location_on_outlined,
                    ),
                  ],
                ),

                const SizedBox(height: NilaSpacing.lg),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveDetails,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NilaColors.primaryBlue,
                      foregroundColor: NilaColors.textPrimary,
                      elevation: 0,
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
                        :  Text(
                            'Save Profile Details',
                            style: NilaTextStyles.button,
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: NilaSpacing.sm),
      child: Text(
        title,
        style: NilaTextStyles.caption.copyWith(
          color: NilaColors.primaryBlue,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  const _DetailCard({
    required this.children,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
        border: Border.all(color: NilaColors.surfaceElevated),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: NilaColors.blueSoft),
      title: Text(label, style: NilaTextStyles.caption),
      subtitle: Text(
        value,
        style: NilaTextStyles.body.copyWith(
          color: NilaColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: trailing,
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const _ProfileField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      style:  TextStyle(color: NilaColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: NilaColors.surfaceElevated,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NilaSpacing.inputRadius),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _GenderRadioSelector extends StatelessWidget {
  final NilaAvatarGender selected;
  final ValueChanged<NilaAvatarGender> onChanged;

  const _GenderRadioSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const options = [
      (
        value: NilaAvatarGender.male,
        label: 'Male',
        icon: Icons.male_rounded,
      ),
      (
        value: NilaAvatarGender.female,
        label: 'Female',
        icon: Icons.female_rounded,
      ),
      (
        value: NilaAvatarGender.neutral,
        label: 'Others',
        icon: Icons.transgender_rounded,
      ),
    ];

    return Row(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: NilaSpacing.sm),
          Expanded(
            child: _GenderRadioButton(
              label: options[i].label,
              symbolIcon: options[i].icon,
              isSelected: selected == options[i].value,
              onTap: () => onChanged(options[i].value),
            ),
          ),
        ],
      ],
    );
  }
}

class _GenderRadioButton extends StatelessWidget {
  final String label;
  final IconData symbolIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderRadioButton({
    required this.label,
    required this.symbolIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NilaSpacing.inputRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? NilaColors.primaryBlue.withValues(alpha: 0.16)
              : NilaColors.surfaceElevated,
          borderRadius: BorderRadius.circular(NilaSpacing.inputRadius),
          border: Border.all(
            color: isSelected
                ? NilaColors.primaryBlue
                : NilaColors.surfaceElevated,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? NilaColors.primaryBlue
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? NilaColors.primaryBlue
                      : NilaColors.textMuted,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Icon(
                      symbolIcon,
                      size: 14,
                      color: NilaColors.textPrimary,
                    )
                  : null,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected
                      ? NilaColors.textPrimary
                      : NilaColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
