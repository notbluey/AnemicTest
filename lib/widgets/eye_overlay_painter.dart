import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// CustomPainter that draws a rounded scan frame for conjunctival capture.
class EyeOverlayPainter extends CustomPainter {
  const EyeOverlayPainter({required this.scanProgress});

  final double scanProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final frameRect = Rect.fromCenter(
      center: center.translate(0, size.height * 0.04),
      width: size.width * 0.78,
      height: size.height * 0.38,
    );
    final frameRRect = RRect.fromRectAndRadius(
      frameRect,
      const Radius.circular(34),
    );

    canvas.saveLayer(Offset.zero & size, Paint());

    final Paint overlayPaint = Paint()
      ..color = const Color(0xA6000000)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Offset.zero & size, overlayPaint);

    final Paint clearPaint = Paint()
      ..blendMode = ui.BlendMode.clear
      ..style = PaintingStyle.fill;
    canvas.drawRRect(frameRRect, clearPaint);

    canvas.restore();

    final Paint glowPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x99FFB9C4), Color(0x99FFFFFF), Color(0x99FFE7B8)],
      ).createShader(frameRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawRRect(frameRRect, glowPaint);

    final Paint borderPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFF8F5), Color(0xFFEFF7FF)],
      ).createShader(frameRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawRRect(frameRRect, borderPaint);

    final scanInset = 28.0;
    final scanTop = frameRect.top + 44;
    final scanBottom = frameRect.bottom - 44;
    final scanY = ui.lerpDouble(scanTop, scanBottom, scanProgress)!;
    final scanRect = Rect.fromLTWH(
      frameRect.left + scanInset,
      scanY - 2,
      frameRect.width - (scanInset * 2),
      4,
    );

    final glowLinePaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Colors.transparent,
          Color(0x33FFFFFF),
          Color(0xFFFFF8F5),
          Color(0x33FFFFFF),
          Colors.transparent,
        ],
      ).createShader(scanRect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(scanRect, const Radius.circular(999)),
      glowLinePaint,
    );

    final linePaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Colors.transparent,
          Color(0xFFFF9A8E),
          Color(0xFFFFFFFF),
          Color(0xFFFFDAD2),
          Colors.transparent,
        ],
      ).createShader(scanRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(scanRect, const Radius.circular(999)),
      linePaint,
    );

    final cornerPaint = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    const handleRadius = 14.0;
    for (final corner in [
      frameRect.topLeft,
      frameRect.topRight,
      frameRect.bottomLeft,
      frameRect.bottomRight,
    ]) {
      canvas.drawCircle(corner, handleRadius, cornerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant EyeOverlayPainter oldDelegate) {
    return oldDelegate.scanProgress != scanProgress;
  }
}
