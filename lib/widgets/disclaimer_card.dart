import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'soft_panel.dart';

/// A warning/disclaimer card with an amber left border, light amber background,
/// and a warning icon. Used to display medical disclaimers and important
/// notices throughout the app.
class DisclaimerCard extends StatelessWidget {
  /// The disclaimer / warning text to display.
  final String text;

  const DisclaimerCard({super.key, required this.text});

  static const Color _amberBorder = Color(0xFFF59E0B); // Amber-500
  static const Color _amberBackground = Color(0xFFFFFBEB); // Amber-50
  static const Color _amberIcon = Color(0xFFD97706); // Amber-600

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accents = theme.extension<AppAccentColors>()!;

    return SoftPanel(
      colors: const [_amberBackground, Color(0xFFFFF6DF)],
      border: Border.all(color: accents.outline.withValues(alpha: 0.9)),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              shape: BoxShape.circle,
              border: Border.all(color: _amberBorder.withValues(alpha: 0.28)),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: _amberIcon,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Catatan medis',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF8A4A09),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF8A4A09),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
