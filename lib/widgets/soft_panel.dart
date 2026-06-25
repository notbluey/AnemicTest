import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SoftPanel extends StatelessWidget {
  const SoftPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.colors,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.border,
    this.shadows,
    this.onTap,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final List<Color>? colors;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final BorderRadiusGeometry borderRadius;
  final BoxBorder? border;
  final List<BoxShadow>? shadows;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: colors == null ? Colors.white : null,
        gradient: colors == null
            ? null
            : LinearGradient(begin: begin, end: end, colors: colors!),
        borderRadius: borderRadius,
        border: border ?? Border.all(color: AppTheme.outline),
        boxShadow: shadows ?? AppTheme.softShadow,
      ),
      child: Padding(padding: padding, child: child),
    );

    final wrapped = onTap == null
        ? content
        : Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: borderRadius is BorderRadius
                  ? borderRadius as BorderRadius
                  : BorderRadius.circular(28),
              child: content,
            ),
          );

    if (margin == null) return wrapped;
    return Padding(padding: margin!, child: wrapped);
  }
}
