import 'dart:ui';

class CropSelection {
  const CropSelection({
    required this.bounds,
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
  });

  final Rect bounds;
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
}
