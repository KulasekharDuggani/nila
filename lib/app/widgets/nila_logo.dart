import 'package:flutter/material.dart';

import '../theme/nila_colors.dart';

class NilaLogo extends StatelessWidget {
  final double size;

  const NilaLogo({
    super.key,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient:  LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF55A4FF),
            NilaColors.primaryBlue,
            Color(0xFF1743B5),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: NilaColors.primaryBlue.withValues(alpha: 0.28),
            blurRadius: size * 0.35,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'N',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.56,
              fontWeight: FontWeight.w700,
              height: 1,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: size * 0.08,
                  offset: Offset(0, size * 0.03),
                ),
              ],
            ),
          ),
          Positioned(
            top: size * 0.15,
            right: size * 0.15,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white.withValues(alpha: 0.92),
              size: size * 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
