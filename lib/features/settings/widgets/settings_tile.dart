import 'package:flutter/material.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_text_style.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 4,
      ),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: NilaColors.primaryBlue.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: NilaColors.primaryBlue,
          size: 21,
        ),
      ),
      title: Text(
        title,
        style: NilaTextStyles.body.copyWith(
          color: NilaColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                subtitle!,
                style: NilaTextStyles.caption.copyWith(
                  color: NilaColors.textSecondary,
                ),
              ),
            ),
      trailing: trailing ??
          const Icon(
            Icons.chevron_right_rounded,
            color: NilaColors.textSecondary,
          ),
      onTap: onTap,
    );
  }
}