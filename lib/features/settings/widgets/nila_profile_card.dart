import 'package:flutter/material.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_spacing.dart';
import '../../../app/theme/nila_text_style.dart';
import '../../../app/widgets/nila_user_avatar.dart';
import '../services/nila_profile_preferences_service.dart';

class NilaProfileCard extends StatelessWidget {
  final String? username;
  final String? nilaId;
  final NilaProfilePreferences preferences;
  final VoidCallback onAvatarTap;
  final VoidCallback onCardTap;

  const NilaProfileCard({
    super.key,
    required this.username,
    required this.nilaId,
    required this.preferences,
    required this.onAvatarTap,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedUsername = username?.trim() ?? '';
    final displayUsername =
        trimmedUsername.isEmpty ? 'Set your username' : '@$trimmedUsername';
    final displayId = (nilaId != null && nilaId!.trim().isNotEmpty)
        ? nilaId!.trim()
        : 'NILA ID pending';

    return InkWell(
      onTap: onCardTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        margin: const EdgeInsets.only(bottom: NilaSpacing.lg),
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
        child: Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAvatarTap,
              child: NilaUserAvatar(
                preferences: preferences,
                size: 78,
                showEditBadge: true,
              ),
            ),
            const SizedBox(width: NilaSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      displayUsername,
                      style: NilaTextStyles.sectionTitle.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: NilaColors.primaryBlue.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      displayId,
                      style: NilaTextStyles.caption.copyWith(
                        color: NilaColors.blueSoft,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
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
