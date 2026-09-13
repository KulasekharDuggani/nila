import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import '../onboarding/state/onboarding_controller.dart';
import '../../core/security/secure_storage_service.dart';

class SettingsScreen extends StatefulWidget {
  final OnboardingController controller;

  const SettingsScreen({
    super.key,
    required this.controller,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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
          content: Text('Please enter an assistant name.'),
        ),
      );
      return;
    }

    final finalPronunciation =
        pronunciation.isEmpty ? name : pronunciation;

    try {
      // Update the live controller first.
      widget.controller.setAssistantName(name);
      widget.controller.setPronunciation(
        finalPronunciation,
      );
      widget.controller.setPersonality(
        _selectedPersonality,
      );

      // Persist the same configuration securely.
      await _secureStorage.saveAssistantConfiguration(
        assistantName: name,
        pronunciation: finalPronunciation,
        personality: _selectedPersonality,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('NILA identity updated.'),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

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
    final identity = widget.controller.data.identity;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        10,
        NilaSpacing.md,
        10,
        100,
      ),
      children: [
        _buildIdentityHeader(identity.name),

        const SizedBox(
          height: NilaSpacing.lg,
        ),

        const Text(
          'Assistant identity',
          style: NilaTextStyles.sectionTitle,
        ),

        const SizedBox(
          height: NilaSpacing.md,
        ),

        _buildNameField(),

        const SizedBox(
          height: NilaSpacing.md,
        ),

        _buildPronunciationField(),

        const SizedBox(
          height: NilaSpacing.md,
        ),

        _buildPersonalityField(),

        const SizedBox(
          height: NilaSpacing.lg,
        ),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _saveIdentity,
            icon: const Icon(Icons.save_outlined),
            label: const Text(
              'Save changes',
              style: NilaTextStyles.button,
            ),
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
          ),
        ),

        const SizedBox(
          height: NilaSpacing.xl,
        ),

        const Text(
          'About identity',
          style: NilaTextStyles.sectionTitle,
        ),

        const SizedBox(
          height: NilaSpacing.md,
        ),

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
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: NilaColors.primaryBlue,
              ),
              SizedBox(
                width: NilaSpacing.sm,
              ),
              Expanded(
                child: Text(
                  'The assistant name and pronunciation are used when NILA talks to you. Personality controls the style used by the assistant.',
                  style: NilaTextStyles.caption,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIdentityHeader(String name) {
    return Container(
      padding: const EdgeInsets.all(
        NilaSpacing.lg,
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
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: NilaColors.primaryBlue.withValues(
                alpha: 0.12,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assistant_outlined,
              size: 32,
              color: NilaColors.primaryBlue,
            ),
          ),
          const SizedBox(
            width: NilaSpacing.md,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(
                  height: 4,
                ),
                const Text(
                  'Your personal assistant',
                  style: NilaTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return TextField(
      controller: _nameController,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: 'Assistant name',
        hintText: 'Enter assistant name',
        prefixIcon: const Icon(
          Icons.badge_outlined,
        ),
        filled: true,
        fillColor: NilaColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            NilaSpacing.cardRadius,
          ),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildPronunciationField() {
    return TextField(
      controller: _pronunciationController,
      decoration: InputDecoration(
        labelText: 'Pronunciation',
        hintText: 'How NILA should pronounce the name',
        prefixIcon: const Icon(
          Icons.record_voice_over_outlined,
        ),
        filled: true,
        fillColor: NilaColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            NilaSpacing.cardRadius,
          ),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildPersonalityField() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: NilaSpacing.md,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedPersonality,
        decoration: const InputDecoration(
          labelText: 'Personality',
          prefixIcon: Icon(
            Icons.psychology_outlined,
          ),
          border: InputBorder.none,
        ),
        items: _personalities.map(
          (personality) {
            return DropdownMenuItem<String>(
              value: personality,
              child: Text(personality),
            );
          },
        ).toList(),
        onChanged: (value) {
          if (value == null) return;

          setState(() {
            _selectedPersonality = value;
          });
        },
      ),
    );
  }
}