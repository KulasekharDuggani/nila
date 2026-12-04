import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/nila_colors.dart';
import '../../features/settings/services/nila_profile_preferences_service.dart';

/// Displays the user's uploaded/captured profile picture (data URI, network
/// URL, or local file path) when available, or a gender-based AI avatar fallback.
class NilaUserAvatar extends StatelessWidget {
  final NilaProfilePreferences preferences;
  final double size;
  final bool showEditBadge;

  const NilaUserAvatar({
    super.key,
    required this.preferences,
    this.size = 78,
    this.showEditBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final avatarSource = preferences.avatarUrl?.trim();
    final hasImage = avatarSource != null && avatarSource.isNotEmpty;
    final badgeSize = (size * 0.33).clamp(16.0, 28.0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: _gradientForGender(preferences.gender),
            border: Border.all(
              color: NilaColors.primaryBlue.withValues(alpha: 0.65),
              width: size >= 60 ? 2 : 1.5,
            ),
          ),
          child: ClipOval(
            child: hasImage
                ? _buildAvatarImage(avatarSource)
                : _AiAvatarFallback(
                    gender: preferences.gender,
                    size: size,
                  ),
          ),
        ),
        if (showEditBadge)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: NilaColors.background,
                shape: BoxShape.circle,
                border: Border.all(color: NilaColors.surfaceElevated, width: 2),
              ),
              child: Icon(
                hasImage ? Icons.camera_alt_outlined : Icons.auto_awesome,
                size: badgeSize * 0.5,
                color:
                    hasImage ? NilaColors.textPrimary : NilaColors.safetyGreen,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatarImage(String source) {
    if (source.startsWith('data:image/svg+xml;base64,')) {
      final commaIndex = source.indexOf(',');
      if (commaIndex != -1) {
        try {
          final svgString = utf8.decode(
            base64Decode(source.substring(commaIndex + 1)),
          );
          return SvgPicture.string(
            svgString,
            width: size,
            height: size,
            fit: BoxFit.cover,
          );
        } catch (_) {
          return _AiAvatarFallback(
            gender: preferences.gender,
            size: size,
          );
        }
      }
    }

    if (source.startsWith('data:image/')) {
      final commaIndex = source.indexOf(',');
      if (commaIndex != -1) {
        try {
          final bytes = base64Decode(source.substring(commaIndex + 1));
          return Image.memory(
            bytes,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _AiAvatarFallback(
              gender: preferences.gender,
              size: size,
            ),
          );
        } catch (_) {
          return _AiAvatarFallback(
            gender: preferences.gender,
            size: size,
          );
        }
      }
    }

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _AiAvatarFallback(
          gender: preferences.gender,
          size: size,
        ),
      );
    }

    return Image.file(
      File(source),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _AiAvatarFallback(
        gender: preferences.gender,
        size: size,
      ),
    );
  }

  LinearGradient _gradientForGender(NilaAvatarGender gender) {
    switch (gender) {
      case NilaAvatarGender.female:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F46E5), Color(0xFF9333EA)],
        );
      case NilaAvatarGender.male:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D4ED8), Color(0xFF06B6D4)],
        );
      case NilaAvatarGender.neutral:
        return  LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [NilaColors.primaryBlue, NilaColors.safetyGreen],
        );
    }
  }
}

class _AiAvatarFallback extends StatelessWidget {
  final NilaAvatarGender gender;
  final double size;

  const _AiAvatarFallback({
    required this.gender,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final icon = switch (gender) {
      NilaAvatarGender.female => Icons.face_3_rounded,
      NilaAvatarGender.male => Icons.face_6_rounded,
      NilaAvatarGender.neutral => Icons.face_rounded,
    };

    return Center(
      child: Icon(
        icon,
        size: size * 0.54,
        color: NilaColors.textPrimary,
      ),
    );
  }
}
