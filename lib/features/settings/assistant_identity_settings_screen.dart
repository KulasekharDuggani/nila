import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../../core/security/secure_storage_service.dart';
import '../onboarding/state/onboarding_controller.dart';

class AssistantIdentitySettingsScreen extends StatefulWidget {
  final OnboardingController controller;
  final VoidCallback? onIdentityChanged;

  const AssistantIdentitySettingsScreen({
    super.key,
    required this.controller,
    this.onIdentityChanged,
  });

  @override
  State<AssistantIdentitySettingsScreen> createState() =>
      _AssistantIdentitySettingsScreenState();
}

class _AssistantIdentitySettingsScreenState
    extends State<AssistantIdentitySettingsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _pronunciationController;

  final SecureStorageService _secureStorage =
      SecureStorageService();

  static const List<String> _personalities = [
    'Calm & gentle',
    'Friendly & warm',
    'Professional',
    'Cheerful',
    'Simple & direct',
  ];

  late String _selectedPersonality;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final identity = widget.controller.data.identity;

    _nameController = TextEditingController(
      text: identity.name,
    );

    _pronunciationController = TextEditingController(
      text: identity.pronunciation,
    );

    _selectedPersonality =
        _personalities.contains(identity.personality)
            ? identity.personality
            : _personalities.first;

    _loadSavedIdentity();
  }

  Future<void> _loadSavedIdentity() async {
    try {
      final name =
          await _secureStorage.getAssistantName();

      final pronunciation =
          await _secureStorage.getPronunciation();

      final personality =
          await _secureStorage.getPersonality();

      if (!mounted) {
        return;
      }

      if (name != null && name.isNotEmpty) {
        _nameController.text = name;

        widget.controller.setAssistantName(name);
      }

      if (pronunciation != null &&
          pronunciation.isNotEmpty) {
        _pronunciationController.text =
            pronunciation;

        widget.controller.setPronunciation(
          pronunciation,
        );
      }

      if (personality != null &&
          _personalities.contains(personality)) {
        setState(() {
          _selectedPersonality = personality;
        });

        widget.controller.setPersonality(
          personality,
        );
      }
    } catch (error) {
      debugPrint(
        'NILA: failed to load assistant identity: $error',
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pronunciationController.dispose();
    super.dispose();
  }

  Future<void> _saveIdentity() async {
    final name = _nameController.text.trim();

    final pronunciation =
        _pronunciationController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter an assistant name.',
          ),
        ),
      );

      return;
    }

    final finalPronunciation =
        pronunciation.isEmpty
            ? name
            : pronunciation;

    setState(() {
      _isSaving = true;
    });

    try {
      // Update the live controller.
      widget.controller.setAssistantName(name);

      widget.controller.setPronunciation(
        finalPronunciation,
      );

      widget.controller.setPersonality(
        _selectedPersonality,
      );

      widget.onIdentityChanged?.call();

      // Persist securely.
      await _secureStorage.saveAssistantConfiguration(
        assistantName: name,
        pronunciation: finalPronunciation,
        personality: _selectedPersonality,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Assistant identity saved.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      debugPrint(
        'NILA: failed to save assistant identity: $error',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save assistant identity.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName =
        _nameController.text.trim().isEmpty
            ? 'Your assistant'
            : _nameController.text.trim();

    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        backgroundColor: NilaColors.background,
        foregroundColor: NilaColors.textPrimary,
        elevation: 0,
        title: const Text(
          'Assistant Identity',
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(
            NilaSpacing.md,
          ),
          children: [
            // Identity preview
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: NilaColors.surface,
                borderRadius: BorderRadius.circular(
                  NilaSpacing.cardRadius,
                ),
                border: Border.all(
                  color: NilaColors.surfaceElevated,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: NilaColors.primaryBlue,
                      borderRadius:
                          BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 29,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style:
                              NilaTextStyles.sectionTitle,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Your NILA assistant identity',
                          style:
                              NilaTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: NilaSpacing.lg,
            ),

            const Text(
              'IDENTITY',
              style: NilaTextStyles.caption,
            ),

            const SizedBox(
              height: NilaSpacing.sm,
            ),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: NilaColors.surface,
                borderRadius: BorderRadius.circular(
                  NilaSpacing.cardRadius,
                ),
                border: Border.all(
                  color: NilaColors.surfaceElevated,
                ),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    onChanged: (_) {
                      setState(() {});
                    },
                    decoration:
                        const InputDecoration(
                      labelText: 'Assistant name',
                      hintText: 'Example: NILA',
                      prefixIcon: Icon(
                        Icons.badge_outlined,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: NilaSpacing.md,
                  ),

                  TextField(
                    controller:
                        _pronunciationController,
                    decoration:
                        const InputDecoration(
                      labelText: 'Pronunciation',
                      hintText: 'Example: Nee-la',
                      prefixIcon: Icon(
                        Icons.record_voice_over_outlined,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: NilaSpacing.md,
                  ),

                  DropdownButtonFormField<String>(
                    initialValue:
                        _selectedPersonality,
                    decoration:
                        const InputDecoration(
                      labelText: 'Personality',
                      prefixIcon: Icon(
                        Icons.psychology_outlined,
                      ),
                    ),
                    items: _personalities
                        .map(
                          (personality) =>
                              DropdownMenuItem<String>(
                            value: personality,
                            child: Text(personality),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }

                      setState(() {
                        _selectedPersonality =
                            value;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: NilaSpacing.lg,
            ),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed:
                    _isSaving
                        ? null
                        : _saveIdentity,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.save_outlined,
                      ),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : 'Save changes',
                  style: NilaTextStyles.button,
                ),
              ),
            ),

            const SizedBox(
              height: NilaSpacing.lg,
            ),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: NilaColors.surface,
                borderRadius: BorderRadius.circular(
                  NilaSpacing.cardRadius,
                ),
                border: Border.all(
                  color: NilaColors.surfaceElevated,
                ),
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: NilaColors.primaryBlue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'The pronunciation is used when NILA speaks its name. Personality controls the preferred interaction style.',
                      style: NilaTextStyles.caption
                          .copyWith(
                        color:
                            NilaColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}