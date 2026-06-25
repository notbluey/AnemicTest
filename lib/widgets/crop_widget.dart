import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/crop_selection.dart';
import '../theme/app_theme.dart';

/// Interactive crop widget that displays an image and allows the user to select
/// a conjunctiva-focused region. The model still receives the bounding box of
/// this curved guide, keeping preprocessing compatible with rectangular images.
class CropWidget extends StatefulWidget {
  const CropWidget({
    super.key,
    required this.imageBytes,
    required this.imageWidth,
    required this.imageHeight,
    required this.onCropChanged,
    this.fit = BoxFit.contain,
  });

  /// Raw image bytes (e.g. PNG / JPEG).
  final Uint8List imageBytes;

  /// Original image width in pixels.
  final int imageWidth;

  /// Original image height in pixels.
  final int imageHeight;

  /// Called whenever the crop shape changes, with bounds in image space and
  /// curve controls normalized inside that bounds.
  final ValueChanged<CropSelection> onCropChanged;

  /// How the image should fill the crop editor viewport.
  final BoxFit fit;

  @override
  State<CropWidget> createState() => _CropWidgetState();
}

class _CropWidgetState extends State<CropWidget> {
  late Rect _cropRect;

  Rect _imageDisplayRect = Rect.zero;
  Rect _cropBoundsRect = Rect.zero;
  double _scale = 1.0;

  _DragMode? _dragMode;
  Offset _dragStart = Offset.zero;
  late Rect _cropAtDragStart;
  double _topLeftEdgeX = 0.03;
  double _topLeftEdgeDepth = 0.30;
  double _topRightEdgeX = 0.97;
  double _topRightEdgeDepth = 0.30;
  double _topCurveDepth = 0.36;
  double _bottomLeftEdgeX = 0.34;
  double _bottomLeftEdgeDepth = 0.80;
  double _bottomRightEdgeX = 0.66;
  double _bottomRightEdgeDepth = 0.80;
  double _bottomCurveDepth = 0.88;
  double _topLeftEdgeXAtDragStart = 0.03;
  double _topLeftEdgeAtDragStart = 0.30;
  double _topRightEdgeXAtDragStart = 0.97;
  double _topRightEdgeAtDragStart = 0.30;
  double _topCurveAtDragStart = 0.36;
  double _bottomLeftEdgeXAtDragStart = 0.34;
  double _bottomLeftEdgeAtDragStart = 0.80;
  double _bottomRightEdgeXAtDragStart = 0.66;
  double _bottomRightEdgeAtDragStart = 0.80;
  double _bottomCurveAtDragStart = 0.88;
  Size _lastWidgetSize = Size.zero;

  static const double _handleRadius = 10.0;
  static const double _handleHitRadius = 26.0;
  static const double _minCropSize = 72.0;

  @override
  void initState() {
    super.initState();
    _cropRect = Rect.zero;
  }

  void _computeDisplayMetrics(Size widgetSize) {
    final imageAspect = widget.imageWidth / widget.imageHeight;
    final widgetAspect = widgetSize.width / widgetSize.height;

    double displayW;
    double displayH;

    if (widget.fit == BoxFit.cover) {
      if (imageAspect > widgetAspect) {
        displayH = widgetSize.height;
        displayW = widgetSize.height * imageAspect;
      } else {
        displayW = widgetSize.width;
        displayH = widgetSize.width / imageAspect;
      }
    } else {
      if (imageAspect > widgetAspect) {
        displayW = widgetSize.width;
        displayH = widgetSize.width / imageAspect;
      } else {
        displayH = widgetSize.height;
        displayW = widgetSize.height * imageAspect;
      }
    }

    final dx = (widgetSize.width - displayW) / 2;
    final dy = (widgetSize.height - displayH) / 2;

    _imageDisplayRect = Rect.fromLTWH(dx, dy, displayW, displayH);
    _cropBoundsRect = _imageDisplayRect.intersect(Offset.zero & widgetSize);
    _scale = displayW / widget.imageWidth;
  }

  Rect _displayToImage(Rect display) {
    return Rect.fromLTRB(
      (display.left - _imageDisplayRect.left) / _scale,
      (display.top - _imageDisplayRect.top) / _scale,
      (display.right - _imageDisplayRect.left) / _scale,
      (display.bottom - _imageDisplayRect.top) / _scale,
    );
  }

  CropSelection _currentSelection() {
    return CropSelection(
      bounds: _displayToImage(_cropRect),
      topLeftEdgeX: _topLeftEdgeX,
      topLeftEdgeDepth: _topLeftEdgeDepth,
      topRightEdgeX: _topRightEdgeX,
      topRightEdgeDepth: _topRightEdgeDepth,
      topCurveDepth: _topCurveDepth,
      bottomLeftEdgeX: _bottomLeftEdgeX,
      bottomLeftEdgeDepth: _bottomLeftEdgeDepth,
      bottomRightEdgeX: _bottomRightEdgeX,
      bottomRightEdgeDepth: _bottomRightEdgeDepth,
      bottomCurveDepth: _bottomCurveDepth,
    );
  }

  void _initCropRect() {
    final top = _cropBoundsRect.top + _cropBoundsRect.height * 0.56;
    _cropRect = Rect.fromLTRB(
      _cropBoundsRect.left + _cropBoundsRect.width * 0.10,
      top,
      _cropBoundsRect.right - _cropBoundsRect.width * 0.10,
      _cropBoundsRect.bottom - _cropBoundsRect.height * 0.08,
    );
    _resetShapeControls();
  }

  void _resetShapeControls() {
    _topLeftEdgeX = 0.03;
    _topLeftEdgeDepth = 0.30;
    _topRightEdgeX = 0.97;
    _topRightEdgeDepth = 0.30;
    _topCurveDepth = 0.36;
    _bottomLeftEdgeX = 0.34;
    _bottomLeftEdgeDepth = 0.80;
    _bottomRightEdgeX = 0.66;
    _bottomRightEdgeDepth = 0.80;
    _bottomCurveDepth = 0.88;
  }

  Rect _clampCropRect(Rect rect) {
    var left = rect.left.clamp(
      _cropBoundsRect.left,
      _cropBoundsRect.right - _minCropSize,
    );
    var top = rect.top.clamp(
      _cropBoundsRect.top,
      _cropBoundsRect.bottom - _minCropSize,
    );
    var right = rect.right.clamp(
      _cropBoundsRect.left + _minCropSize,
      _cropBoundsRect.right,
    );
    var bottom = rect.bottom.clamp(
      _cropBoundsRect.top + _minCropSize,
      _cropBoundsRect.bottom,
    );

    if (right - left < _minCropSize) {
      if (left == _cropBoundsRect.left) {
        right = left + _minCropSize;
      } else {
        left = right - _minCropSize;
      }
    }

    if (bottom - top < _minCropSize) {
      if (top == _cropBoundsRect.top) {
        bottom = top + _minCropSize;
      } else {
        top = bottom - _minCropSize;
      }
    }

    return Rect.fromLTRB(left, top, right, bottom);
  }

  _DragMode? _hitTest(Offset position) {
    if ((position -
                _edgeHandleOffset(_cropRect, _topLeftEdgeX, _topLeftEdgeDepth))
            .distance <
        _handleHitRadius) {
      return _DragMode.topLeftEdge;
    }
    if ((position -
                _edgeHandleOffset(
                  _cropRect,
                  _topRightEdgeX,
                  _topRightEdgeDepth,
                ))
            .distance <
        _handleHitRadius) {
      return _DragMode.topRightEdge;
    }
    if ((position -
                _edgeHandleOffset(
                  _cropRect,
                  _bottomLeftEdgeX,
                  _bottomLeftEdgeDepth,
                ))
            .distance <
        _handleHitRadius) {
      return _DragMode.bottomLeftEdge;
    }
    if ((position -
                _edgeHandleOffset(
                  _cropRect,
                  _bottomRightEdgeX,
                  _bottomRightEdgeDepth,
                ))
            .distance <
        _handleHitRadius) {
      return _DragMode.bottomRightEdge;
    }
    if ((position - _topCurveHandleOffset(_cropRect)).distance <
        _handleHitRadius) {
      return _DragMode.topCurve;
    }
    if ((position - _bottomCurveHandleOffset(_cropRect)).distance <
        _handleHitRadius) {
      return _DragMode.bottomCurve;
    }
    if ((position - _cropRect.topLeft).distance < _handleHitRadius) {
      return _DragMode.topLeft;
    }
    if ((position - _cropRect.topRight).distance < _handleHitRadius) {
      return _DragMode.topRight;
    }
    if ((position - _cropRect.bottomLeft).distance < _handleHitRadius) {
      return _DragMode.bottomLeft;
    }
    if ((position - _cropRect.bottomRight).distance < _handleHitRadius) {
      return _DragMode.bottomRight;
    }
    if (_cropRect.contains(position)) return _DragMode.move;
    return null;
  }

  void _onPanStart(DragStartDetails details) {
    _dragMode = _hitTest(details.localPosition);
    _dragStart = details.localPosition;
    _cropAtDragStart = _cropRect;
    _topLeftEdgeXAtDragStart = _topLeftEdgeX;
    _topLeftEdgeAtDragStart = _topLeftEdgeDepth;
    _topRightEdgeXAtDragStart = _topRightEdgeX;
    _topRightEdgeAtDragStart = _topRightEdgeDepth;
    _topCurveAtDragStart = _topCurveDepth;
    _bottomLeftEdgeXAtDragStart = _bottomLeftEdgeX;
    _bottomLeftEdgeAtDragStart = _bottomLeftEdgeDepth;
    _bottomRightEdgeXAtDragStart = _bottomRightEdgeX;
    _bottomRightEdgeAtDragStart = _bottomRightEdgeDepth;
    _bottomCurveAtDragStart = _bottomCurveDepth;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_dragMode == null) return;

    final delta = details.localPosition - _dragStart;

    if (_dragMode == _DragMode.topCurve) {
      setState(() {
        _topCurveDepth = (_topCurveAtDragStart + (delta.dy / _cropRect.height))
            .clamp(0.04, _bottomCurveDepth - 0.12)
            .toDouble();
      });
      widget.onCropChanged(_currentSelection());
      return;
    }

    if (_dragMode == _DragMode.topLeftEdge) {
      setState(() {
        _topLeftEdgeX =
            (_topLeftEdgeXAtDragStart + (delta.dx / _cropRect.width))
                .clamp(0.0, _topRightEdgeX - 0.12)
                .toDouble();
        final depth = (_topLeftEdgeAtDragStart + (delta.dy / _cropRect.height))
            .clamp(0.02, _bottomLeftEdgeDepth - 0.08)
            .toDouble();
        _topLeftEdgeDepth = depth;
      });
      widget.onCropChanged(_currentSelection());
      return;
    }

    if (_dragMode == _DragMode.topRightEdge) {
      setState(() {
        _topRightEdgeX =
            (_topRightEdgeXAtDragStart + (delta.dx / _cropRect.width))
                .clamp(_topLeftEdgeX + 0.12, 1.0)
                .toDouble();
        final depth = (_topRightEdgeAtDragStart + (delta.dy / _cropRect.height))
            .clamp(0.02, _bottomRightEdgeDepth - 0.08)
            .toDouble();
        _topRightEdgeDepth = depth;
      });
      widget.onCropChanged(_currentSelection());
      return;
    }

    if (_dragMode == _DragMode.bottomCurve) {
      setState(() {
        _bottomCurveDepth =
            (_bottomCurveAtDragStart + (delta.dy / _cropRect.height))
                .clamp(_topCurveDepth + 0.12, 0.98)
                .toDouble();
      });
      widget.onCropChanged(_currentSelection());
      return;
    }

    if (_dragMode == _DragMode.bottomLeftEdge) {
      setState(() {
        _bottomLeftEdgeX =
            (_bottomLeftEdgeXAtDragStart + (delta.dx / _cropRect.width))
                .clamp(0.0, _bottomRightEdgeX - 0.12)
                .toDouble();
        final depth =
            (_bottomLeftEdgeAtDragStart + (delta.dy / _cropRect.height))
                .clamp(_topLeftEdgeDepth + 0.08, 0.98)
                .toDouble();
        _bottomLeftEdgeDepth = depth;
      });
      widget.onCropChanged(_currentSelection());
      return;
    }

    if (_dragMode == _DragMode.bottomRightEdge) {
      setState(() {
        _bottomRightEdgeX =
            (_bottomRightEdgeXAtDragStart + (delta.dx / _cropRect.width))
                .clamp(_bottomLeftEdgeX + 0.12, 1.0)
                .toDouble();
        final depth =
            (_bottomRightEdgeAtDragStart + (delta.dy / _cropRect.height))
                .clamp(_topRightEdgeDepth + 0.08, 0.98)
                .toDouble();
        _bottomRightEdgeDepth = depth;
      });
      widget.onCropChanged(_currentSelection());
      return;
    }

    late Rect newRect;

    switch (_dragMode!) {
      case _DragMode.topLeft:
        newRect = Rect.fromLTRB(
          _cropAtDragStart.left + delta.dx,
          _cropAtDragStart.top + delta.dy,
          _cropAtDragStart.right,
          _cropAtDragStart.bottom,
        );
      case _DragMode.topRight:
        newRect = Rect.fromLTRB(
          _cropAtDragStart.left,
          _cropAtDragStart.top + delta.dy,
          _cropAtDragStart.right + delta.dx,
          _cropAtDragStart.bottom,
        );
      case _DragMode.bottomLeft:
        newRect = Rect.fromLTRB(
          _cropAtDragStart.left + delta.dx,
          _cropAtDragStart.top,
          _cropAtDragStart.right,
          _cropAtDragStart.bottom + delta.dy,
        );
      case _DragMode.bottomRight:
        newRect = Rect.fromLTRB(
          _cropAtDragStart.left,
          _cropAtDragStart.top,
          _cropAtDragStart.right + delta.dx,
          _cropAtDragStart.bottom + delta.dy,
        );
      case _DragMode.move:
        final width = _cropAtDragStart.width;
        final height = _cropAtDragStart.height;
        final left = (_cropAtDragStart.left + delta.dx).clamp(
          _cropBoundsRect.left,
          _cropBoundsRect.right - width,
        );
        final top = (_cropAtDragStart.top + delta.dy).clamp(
          _cropBoundsRect.top,
          _cropBoundsRect.bottom - height,
        );
        newRect = Rect.fromLTWH(left, top, width, height);
      case _DragMode.topCurve:
      case _DragMode.bottomCurve:
      case _DragMode.topLeftEdge:
      case _DragMode.topRightEdge:
      case _DragMode.bottomLeftEdge:
      case _DragMode.bottomRightEdge:
        return;
    }

    setState(() {
      _cropRect = _clampCropRect(newRect);
    });

    widget.onCropChanged(_currentSelection());
  }

  void _onPanEnd(DragEndDetails details) {
    _dragMode = null;
  }

  Offset _topCurveHandleOffset(Rect rect) {
    return Offset(rect.center.dx, rect.top + rect.height * _topCurveDepth);
  }

  Offset _bottomCurveHandleOffset(Rect rect) {
    return Offset(rect.center.dx, rect.top + rect.height * _bottomCurveDepth);
  }

  Offset _edgeHandleOffset(Rect rect, double xFactor, double depth) {
    return Offset(
      rect.left + rect.width * xFactor,
      rect.top + rect.height * depth,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final widgetSize = Size(constraints.maxWidth, constraints.maxHeight);
        _computeDisplayMetrics(widgetSize);

        if (_cropRect == Rect.zero || _lastWidgetSize != widgetSize) {
          _initCropRect();
          _lastWidgetSize = widgetSize;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onCropChanged(_currentSelection());
          });
        }

        return GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          child: Stack(
            children: [
              Container(
                width: widgetSize.width,
                height: widgetSize.height,
                color: const Color(0xFF1E293B),
              ),
              Positioned(
                left: _imageDisplayRect.left,
                top: _imageDisplayRect.top,
                width: _imageDisplayRect.width,
                height: _imageDisplayRect.height,
                child: Image.memory(widget.imageBytes, fit: BoxFit.fill),
              ),
              CustomPaint(
                size: widgetSize,
                painter: _CropPainter(
                  imageDisplayRect: _imageDisplayRect,
                  cropRect: _cropRect,
                  topLeftEdgeX: _topLeftEdgeX,
                  topLeftEdgeDepth: _topLeftEdgeDepth,
                  topRightEdgeX: _topRightEdgeX,
                  topRightEdgeDepth: _topRightEdgeDepth,
                  topCurveDepth: _topCurveDepth,
                  bottomLeftEdgeX: _bottomLeftEdgeX,
                  bottomLeftEdgeDepth: _bottomLeftEdgeDepth,
                  bottomRightEdgeX: _bottomRightEdgeX,
                  bottomRightEdgeDepth: _bottomRightEdgeDepth,
                  bottomCurveDepth: _bottomCurveDepth,
                  handleRadius: _handleRadius,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

enum _DragMode {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  topLeftEdge,
  topRightEdge,
  topCurve,
  bottomLeftEdge,
  bottomRightEdge,
  bottomCurve,
  move,
}

class _CropPainter extends CustomPainter {
  _CropPainter({
    required this.imageDisplayRect,
    required this.cropRect,
    required this.topLeftEdgeX,
    required this.topLeftEdgeDepth,
    required this.topRightEdgeX,
    required this.topRightEdgeDepth,
    required this.topCurveDepth,
    required this.bottomLeftEdgeX,
    required this.bottomLeftEdgeDepth,
    required this.bottomRightEdgeX,
    required this.bottomRightEdgeDepth,
    required this.bottomCurveDepth,
    required this.handleRadius,
  });

  final Rect imageDisplayRect;
  final Rect cropRect;
  final double topLeftEdgeX;
  final double topLeftEdgeDepth;
  final double topRightEdgeX;
  final double topRightEdgeDepth;
  final double topCurveDepth;
  final double bottomLeftEdgeX;
  final double bottomLeftEdgeDepth;
  final double bottomRightEdgeX;
  final double bottomRightEdgeDepth;
  final double bottomCurveDepth;
  final double handleRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final bandPath = _curvedBandPath(
      cropRect,
      topLeftEdgeX,
      topLeftEdgeDepth,
      topRightEdgeX,
      topRightEdgeDepth,
      topCurveDepth,
      bottomLeftEdgeX,
      bottomLeftEdgeDepth,
      bottomRightEdgeX,
      bottomRightEdgeDepth,
      bottomCurveDepth,
    );
    final topLeft = _edgeHandleOffset(cropRect, topLeftEdgeX, topLeftEdgeDepth);
    final topRight = _edgeHandleOffset(
      cropRect,
      topRightEdgeX,
      topRightEdgeDepth,
    );
    final bottomLeft = _edgeHandleOffset(
      cropRect,
      bottomLeftEdgeX,
      bottomLeftEdgeDepth,
    );
    final bottomRight = _edgeHandleOffset(
      cropRect,
      bottomRightEdgeX,
      bottomRightEdgeDepth,
    );

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      imageDisplayRect,
      Paint()
        ..color = const Color(0x82000000)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      bandPath,
      Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.fill,
    );
    canvas.restore();

    canvas.drawPath(
      bandPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );

    canvas.drawRect(
      cropRect,
      Paint()
        ..color = const Color(0xFFF6F1EE).withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    canvas.drawPath(
      bandPath,
      Paint()
        ..color = const Color(0xFFF6F1EE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    final sidePaint = Paint()
      ..color = AppTheme.primary.withValues(alpha: 0.86)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.2;
    canvas.drawLine(topLeft, bottomLeft, sidePaint);
    canvas.drawLine(topRight, bottomRight, sidePaint);

    final guidePaint = Paint()
      ..color = const Color(0xFFF6F1EE).withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (var i = 1; i <= 2; i++) {
      final x = cropRect.left + cropRect.width * i / 3;
      canvas.drawLine(
        Offset(x, cropRect.top + cropRect.height * 0.20),
        Offset(x, cropRect.bottom - cropRect.height * 0.10),
        guidePaint,
      );
    }

    for (final offset in const [0.16, 0.50]) {
      final y = cropRect.top + cropRect.height * offset;
      final guide = Path()
        ..moveTo(cropRect.left + cropRect.width * 0.08, y)
        ..quadraticBezierTo(
          cropRect.center.dx,
          y + cropRect.height * ((topCurveDepth + bottomCurveDepth) / 2 - 0.48),
          cropRect.right - cropRect.width * 0.08,
          y,
        );
      canvas.drawPath(guide, guidePaint);
    }

    final topCurveHandle = _topCurveHandleOffset(cropRect, topCurveDepth);
    final bottomCurveHandle = _bottomCurveHandleOffset(
      cropRect,
      bottomCurveDepth,
    );
    final edgeHandles = [topLeft, topRight, bottomLeft, bottomRight];
    canvas.drawLine(
      Offset(topCurveHandle.dx, topCurveHandle.dy - 28),
      topCurveHandle,
      Paint()
        ..color = const Color(0xFFF6F1EE).withValues(alpha: 0.70)
        ..strokeWidth = 1.4,
    );
    canvas.drawLine(
      Offset(bottomCurveHandle.dx, bottomCurveHandle.dy + 28),
      bottomCurveHandle,
      Paint()
        ..color = const Color(0xFFF6F1EE).withValues(alpha: 0.70)
        ..strokeWidth = 1.4,
    );

    final handleFillPaint = Paint()
      ..color = AppTheme.primary
      ..style = PaintingStyle.fill;
    final handleBorderPaint = Paint()
      ..color = const Color(0xFFFFF9F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final outerHandleFillPaint = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..style = PaintingStyle.fill;
    final outerHandleBorderPaint = Paint()
      ..color = const Color(0x99F6F1EE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (final corner in [
      cropRect.topLeft,
      cropRect.topRight,
      cropRect.bottomLeft,
      cropRect.bottomRight,
    ]) {
      canvas.drawCircle(corner, handleRadius * 0.68, outerHandleFillPaint);
      canvas.drawCircle(corner, handleRadius * 0.68, outerHandleBorderPaint);
    }

    for (final curveHandle in [
      ...edgeHandles,
      topCurveHandle,
      bottomCurveHandle,
    ]) {
      canvas.drawCircle(curveHandle, handleRadius * 1.02, handleFillPaint);
      canvas.drawCircle(curveHandle, handleRadius * 1.02, handleBorderPaint);
    }
  }

  Path _curvedBandPath(
    Rect rect,
    double topLeftEdgeX,
    double topLeftEdgeDepth,
    double topRightEdgeX,
    double topRightEdgeDepth,
    double topCurveDepth,
    double bottomLeftEdgeX,
    double bottomLeftEdgeDepth,
    double bottomRightEdgeX,
    double bottomRightEdgeDepth,
    double bottomCurveDepth,
  ) {
    final topLeft = Offset(
      rect.left + rect.width * topLeftEdgeX,
      rect.top + rect.height * topLeftEdgeDepth,
    );
    final topRight = Offset(
      rect.left + rect.width * topRightEdgeX,
      rect.top + rect.height * topRightEdgeDepth,
    );
    final bottomLeft = Offset(
      rect.left + rect.width * bottomLeftEdgeX,
      rect.top + rect.height * bottomLeftEdgeDepth,
    );
    final bottomRight = Offset(
      rect.left + rect.width * bottomRightEdgeX,
      rect.top + rect.height * bottomRightEdgeDepth,
    );
    final topControlY = rect.top + rect.height * topCurveDepth;
    final bottomControlY = rect.top + rect.height * bottomCurveDepth;

    return Path()
      ..moveTo(topLeft.dx, topLeft.dy)
      ..quadraticBezierTo(rect.center.dx, topControlY, topRight.dx, topRight.dy)
      ..lineTo(bottomRight.dx, bottomRight.dy)
      ..quadraticBezierTo(
        rect.center.dx,
        bottomControlY,
        bottomLeft.dx,
        bottomLeft.dy,
      )
      ..close();
  }

  Offset _topCurveHandleOffset(Rect rect, double topCurveDepth) {
    return Offset(rect.center.dx, rect.top + rect.height * topCurveDepth);
  }

  Offset _bottomCurveHandleOffset(Rect rect, double bottomCurveDepth) {
    return Offset(rect.center.dx, rect.top + rect.height * bottomCurveDepth);
  }

  Offset _edgeHandleOffset(Rect rect, double xFactor, double depth) {
    return Offset(
      rect.left + rect.width * xFactor,
      rect.top + rect.height * depth,
    );
  }

  @override
  bool shouldRepaint(covariant _CropPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect ||
        oldDelegate.imageDisplayRect != imageDisplayRect ||
        oldDelegate.topLeftEdgeX != topLeftEdgeX ||
        oldDelegate.topLeftEdgeDepth != topLeftEdgeDepth ||
        oldDelegate.topRightEdgeX != topRightEdgeX ||
        oldDelegate.topRightEdgeDepth != topRightEdgeDepth ||
        oldDelegate.topCurveDepth != topCurveDepth ||
        oldDelegate.bottomLeftEdgeX != bottomLeftEdgeX ||
        oldDelegate.bottomLeftEdgeDepth != bottomLeftEdgeDepth ||
        oldDelegate.bottomRightEdgeX != bottomRightEdgeX ||
        oldDelegate.bottomRightEdgeDepth != bottomRightEdgeDepth ||
        oldDelegate.bottomCurveDepth != bottomCurveDepth;
  }
}
