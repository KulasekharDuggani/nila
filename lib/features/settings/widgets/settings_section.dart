import 'package:flutter/material.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_spacing.dart';
import '../../../app/theme/nila_text_style.dart';

class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: NilaSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 4,
              bottom: NilaSpacing.sm,
            ),
            child: Text(
              title,
              style: NilaTextStyles.caption.copyWith(
                color: NilaColors.primaryBlue,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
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
              children: List.generate(
                children.length,
                (index) => Column(
                  children: [
                    children[index],
                    if (index < children.length - 1)
                      const Divider(
                        height: 1,
                        indent: 78,
                        color: NilaColors.surfaceElevated,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}