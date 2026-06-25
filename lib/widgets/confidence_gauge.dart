import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated circular gauge that displays a confidence percentage.
///
/// Animates an arc from 0 → [confidence] over 1.5 seconds with an
/// easeOutCubic curve. Colors the arc red for anemia, green for non-anemia.
class ConfidenceGauge extends StatefulWidget {
  /// Confidence value in the range [0.0, 1.0].
  final double confidence;

  /// The color of the gauge arc.
  final Color color;

  const ConfidenceGauge({
    super.key,
    required this.confidence,
    required this.color,
  });

  @override
  State<ConfidenceGauge> createState() => _ConfidenceGaugeState();
}

class _ConfidenceGaugeState extends State<ConfidenceGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  static const Color _backgroundArc = Color(0xFFE8E0DA);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant ConfidenceGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.confidence != widget.confidence ||
        oldWidget.color != widget.color) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = widget.color;
    final Color glowColor = Color.lerp(activeColor, Colors.white, 0.35)!;

    return SizedBox(
      width: 220,
      height: 220,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final double animatedValue = _animation.value * widget.confidence;
          final int percentage = (animatedValue * 100).round();

          return CustomPaint(
            painter: _GaugePainter(
              progress: animatedValue,
              activeColor: activeColor,
              glowColor: glowColor,
              backgroundColor: _backgroundArc,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$percentage%',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: activeColor,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Confidence',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: activeColor.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'AI screening score',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: activeColor.withValues(alpha: 0.78),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Gauge arc painter
// -----------------------------------------------------------------------------

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color glowColor;
  final Color backgroundColor;

  static const double _arcWidth = 16.0;
  static const double _startAngle = -math.pi / 2; // 12 o'clock
  static const double _fullSweep = 2 * math.pi;

  const _GaugePainter({
    required this.progress,
    required this.activeColor,
    required this.glowColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = (math.min(size.width, size.height) - _arcWidth) / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);

    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    final orbitPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 28; i++) {
      final angle = _startAngle + (_fullSweep / 28 * i);
      final dotCenter = Offset(
        center.dx + math.cos(angle) * (radius + 18),
        center.dy + math.sin(angle) * (radius + 18),
      );
      final isActive = i / 28 <= progress;
      orbitPaint.color = (isActive ? glowColor : backgroundColor).withValues(
        alpha: isActive ? 0.45 : 0.55,
      );
      canvas.drawCircle(dotCenter, isActive ? 3.2 : 2.4, orbitPaint);
    }

    // Background arc (full circle).
    final Paint bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _arcWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, _startAngle, _fullSweep, false, bgPaint);

    // Foreground arc.
    if (progress > 0) {
      final sweep = _fullSweep * progress;
      final shaderRect = Rect.fromCircle(center: center, radius: radius + 4);
      final gradient = SweepGradient(
        startAngle: _startAngle,
        endAngle: _startAngle + _fullSweep,
        colors: [glowColor, activeColor, activeColor.withValues(alpha: 0.9)],
        stops: const [0.0, 0.72, 1.0],
      );

      final Paint shadowPaint = Paint()
        ..shader = gradient.createShader(shaderRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _arcWidth + 4
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawArc(arcRect, _startAngle, sweep, false, shadowPaint);

      final Paint fgPaint = Paint()
        ..shader = gradient.createShader(shaderRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _arcWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(arcRect, _startAngle, sweep, false, fgPaint);

      final angle = _startAngle + sweep;
      final dotCenter = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      final dotPaint = Paint()..color = glowColor;
      canvas.drawCircle(dotCenter, 8.5, dotPaint);
      canvas.drawCircle(
        dotCenter,
        16,
        Paint()
          ..color = glowColor.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.glowColor != glowColor;
  }
}
