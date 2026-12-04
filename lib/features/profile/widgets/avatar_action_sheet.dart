import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_spacing.dart';
import '../../../app/theme/nila_text_style.dart';
import '../../../app/widgets/nila_user_avatar.dart';
import 'ollama_ai_avatar_section.dart';
import '../../settings/services/nila_profile_preferences_service.dart';

enum _AvatarAction {
  capture,
  upload,
  aiAvatar,
  view,
  remove,
}

/// Shows a bottom sheet with Capture image, Upload image, and View profile image
/// actions. Invokes [onImageSaved] when a new photo is captured or uploaded.
Future<void> showNilaAvatarActionsSheet({
  required BuildContext context,
  required NilaProfilePreferences preferences,
  required Future<void> Function(String dataUri) onImageSaved,
  Future<void> Function()? onImageRemoved,
}) async {
  final hasCustomImage =
      preferences.avatarUrl != null && preferences.avatarUrl!.trim().isNotEmpty;

  final action = await showModalBottomSheet<_AvatarAction>(
    context: context,
    backgroundColor: NilaColors.surfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NilaSpacing.md,
            NilaSpacing.md,
            NilaSpacing.md,
            NilaSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: NilaColors.textMuted.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: NilaSpacing.md),
               Text(
                'Profile Picture',
                style: NilaTextStyles.sectionTitle,
              ),
              const SizedBox(height: NilaSpacing.sm),
              ListTile(
                leading:  Icon(
                  Icons.camera_alt_outlined,
                  color: NilaColors.primaryBlue,
                ),
                title:  Text(
                  'Capture image',
                  style: TextStyle(color: NilaColors.textPrimary),
                ),
                onTap: () => Navigator.of(sheetContext).pop(_AvatarAction.capture),
              ),
              ListTile(
                leading:  Icon(
                  Icons.photo_library_outlined,
                  color: NilaColors.blueSoft,
                ),
                title:  Text(
                  'Upload image',
                  style: TextStyle(color: NilaColors.textPrimary),
                ),
                onTap: () => Navigator.of(sheetContext).pop(_AvatarAction.upload),
              ),
              ListTile(
                leading:  Icon(
                  Icons.auto_awesome_outlined,
                  color: NilaColors.safetyGreen,
                ),
                title:  Text(
                  'Create AI avatar',
                  style: TextStyle(color: NilaColors.textPrimary),
                ),
                subtitle: const Text('Choose a template or create your own'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_AvatarAction.aiAvatar),
              ),
              ListTile(
                leading:  Icon(
                  Icons.visibility_outlined,
                  color: NilaColors.safetyGreen,
                ),
                title:  Text(
                  'View profile image',
                  style: TextStyle(color: NilaColors.textPrimary),
                ),
                onTap: () => Navigator.of(sheetContext).pop(_AvatarAction.view),
              ),
              if (hasCustomImage && onImageRemoved != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Remove profile image',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_AvatarAction.remove),
                ),
            ],
          ),
        ),
      );
    },
  );

  if (action == null || !context.mounted) {
    return;
  }

  if (action == _AvatarAction.remove && onImageRemoved != null) {
    await onImageRemoved();
    return;
  }

  if (action == _AvatarAction.aiAvatar) {
    await showAiAvatarCreatorSheet(
      context: context,
      gender: preferences.gender,
      onApplyAvatar: (dataUri) async {
        await onImageSaved(dataUri);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('AI avatar set as your profile picture.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
    return;
  }

  if (action == _AvatarAction.view) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: NilaColors.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(NilaSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                 Text(
                  'Profile Picture',
                  style: NilaTextStyles.sectionTitle,
                ),
                const SizedBox(height: NilaSpacing.lg),
                NilaUserAvatar(
                  preferences: preferences,
                  size: 200,
                  showEditBadge: false,
                ),
                const SizedBox(height: NilaSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    return;
  }

  final source = action == _AvatarAction.capture
      ? ImageSource.camera
      : ImageSource.gallery;

  try {
    final picker = ImagePicker();
    XFile? picked = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
      requestFullMetadata: false,
    );

    if (picked == null) {
      final lost = await picker.retrieveLostData();
      if (!lost.isEmpty && lost.file != null) {
        picked = lost.file;
      }
    }

    if (picked == null) {
      return;
    }

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop profile picture',
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Crop profile picture',
          aspectRatioLockEnabled: true,
        ),
      ],
    );
    if (cropped == null) {
      return;
    }

    final bytes = await cropped.readAsBytes();
    if (bytes.isEmpty) {
      throw Exception('Selected image file was empty.');
    }

    final dataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    await onImageSaved(dataUri);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile picture updated.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  } on PlatformException catch (error) {
    if (!context.mounted) return;
    final message = switch (error.code) {
      'camera_access_denied' =>
        'Camera permission denied. Please enable Camera permission in App Settings.',
      'photo_access_denied' =>
        'Photos permission denied. Please allow photo access in App Settings.',
      'no_available_camera' => 'No camera was found on this device.',
      _ => error.message ?? 'Could not access image (${error.code}).',
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not load image: $error'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
