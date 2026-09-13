import 'package:flutter/material.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_text_style.dart';

class SettingsPlaceholderScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const SettingsPlaceholderScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        backgroundColor: NilaColors.background,
        foregroundColor: NilaColors.textPrimary,
        elevation: 0,
        title: Text(
          title,
          style: NilaTextStyles.sectionTitle,
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: NilaColors.primaryBlue.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 36,
                  color: NilaColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: NilaTextStyles.sectionTitle,
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: NilaTextStyles.body,
              ),
              const SizedBox(height: 24),
              Text(
                'Coming next',
                style: NilaTextStyles.caption.copyWith(
                  color: NilaColors.primaryBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}