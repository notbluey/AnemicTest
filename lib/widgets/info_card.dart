import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'soft_panel.dart';

/// A reusable informational card with an icon badge on the left and
/// title + description text on the right.
///
/// Commonly used for educational content, feature highlights, or
/// step-by-step instructions throughout the app.
class InfoCard extends StatelessWidget {
  /// Icon displayed inside the colored circle.
  final IconData icon;

  /// Bold title text.
  final String title;

  /// Supporting description text.
  final String description;

  /// Optional accent color for the icon circle. Defaults to primary teal.
  final Color? color;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.color,
  });

  static const Color _defaultColor = AppTheme.secondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accents = theme.extension<AppAccentColors>()!;
    final Color accentColor = color ?? _defaultColor;

    return SoftPanel(
      colors: [
        accentColor.withValues(alpha: 0.14),
        Colors.white.withValues(alpha: 0.94),
      ],
      border: Border.all(color: accents.outline.withValues(alpha: 0.8)),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(icon, color: accentColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.66),
                    height: 1.45,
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
