import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Service for image preprocessing before TFLite inference.
///
/// Handles cropping, resizing, and ImageNet normalization to produce
/// a Float32List in NHWC [1, 224, 224, 3] layout.
class PreprocessingService {
  PreprocessingService._();

  static const int _inputSize = 224;
  static const int _resizeShortSide = 256;

  // ImageNet normalization parameters
  static const List<double> _mean = [0.485, 0.456, 0.406];
  static const List<double> _std = [0.229, 0.224, 0.225];

  /// Decodes [imageBytes] and crops to the specified rectangle.
  ///
  /// Returns the cropped [img.Image] or throws if decoding fails.
  static img.Image cropImage(
    Uint8List imageBytes,
    int cropX,
    int cropY,
    int cropWidth,
    int cropHeight, {
    required double topLeftEdgeX,
    required double topLeftEdgeDepth,
    required double topRightEdgeX,
    required double topRightEdgeDepth,
    required double topCurveDepth,
    required double bottomLeftEdgeX,
    required double bottomLeftEdgeDepth,
    required double bottomRightEdgeX,
    required double bottomRightEdgeDepth,
    required double bottomCurveDepth,
  }) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw ArgumentError('Gagal mendekode gambar. Format tidak didukung.');
    }

    final cropped = img.copyCrop(
      decoded,
      x: cropX,
      y: cropY,
      width: cropWidth,
      height: cropHeight,
    );

    return _applyCurvedMask(
      cropped,
      topLeftEdgeX: topLeftEdgeX,
      topLeftEdgeDepth: topLeftEdgeDepth,
      topRightEdgeX: topRightEdgeX,
      topRightEdgeDepth: topRightEdgeDepth,
      topCurveDepth: topCurveDepth,
      bottomLeftEdgeX: bottomLeftEdgeX,
      bottomLeftEdgeDepth: bottomLeftEdgeDepth,
      bottomRightEdgeX: bottomRightEdgeX,
      bottomRightEdgeDepth: bottomRightEdgeDepth,
      bottomCurveDepth: bottomCurveDepth,
    );
  }

  /// Preprocesses a [croppedImage] for TFLite model input.
  ///
  /// Steps:
  /// 1. Resize the short side to 256 while preserving aspect ratio
  /// 2. CenterCrop to 224×224
  /// 3. Normalize pixel values to [0, 1] by dividing by 255
  /// 4. Apply ImageNet standardization: (value - mean) / std
  /// 5. Flatten into NHWC [1, 224, 224, 3] RGB order
  ///
  /// Returns a [Float32List] of length 150528 (1 × 224 × 224 × 3).
  static Float32List preprocessForModel(img.Image croppedImage) {
    final resized = _resizeShortSideTo256(croppedImage);
    final modelImage = _centerCrop224(resized);

    // Allocate output buffer: 1 × 224 × 224 × 3
    final buffer = Float32List(1 * _inputSize * _inputSize * 3);

    int bufferIndex = 0;

    // Iterate row-by-row, pixel-by-pixel (NHWC order)
    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        final pixel = modelImage.getPixel(x, y);

        // Extract RGB channels and normalize to [0, 1]
        final r = pixel.r / 255.0;
        final g = pixel.g / 255.0;
        final b = pixel.b / 255.0;

        // Apply ImageNet standardization
        buffer[bufferIndex++] = (r - _mean[0]) / _std[0];
        buffer[bufferIndex++] = (g - _mean[1]) / _std[1];
        buffer[bufferIndex++] = (b - _mean[2]) / _std[2];
      }
    }

    return buffer;
  }

  static img.Image _resizeShortSideTo256(img.Image source) {
    if (source.width <= 0 || source.height <= 0) {
      throw ArgumentError('Ukuran gambar tidak valid.');
    }

    if (source.width < source.height) {
      return img.copyResize(
        source,
        width: _resizeShortSide,
        interpolation: img.Interpolation.linear,
      );
    }

    return img.copyResize(
      source,
      height: _resizeShortSide,
      interpolation: img.Interpolation.linear,
    );
  }

  static img.Image _centerCrop224(img.Image source) {
    if (source.width < _inputSize || source.height < _inputSize) {
      throw ArgumentError(
        'Gambar hasil resize terlalu kecil untuk center crop 224×224.',
      );
    }

    final cropX = ((source.width - _inputSize) / 2).floor();
    final cropY = ((source.height - _inputSize) / 2).floor();

    return img.copyCrop(
      source,
      x: cropX,
      y: cropY,
      width: _inputSize,
      height: _inputSize,
    );
  }

  static img.Image _applyCurvedMask(
    img.Image source, {
    required double topLeftEdgeX,
    required double topLeftEdgeDepth,
    required double topRightEdgeX,
    required double topRightEdgeDepth,
    required double topCurveDepth,
    required double bottomLeftEdgeX,
    required double bottomLeftEdgeDepth,
    required double bottomRightEdgeX,
    required double bottomRightEdgeDepth,
    required double bottomCurveDepth,
  }) {
    final width = source.width;
    final height = source.height;
    if (width <= 0 || height <= 0) return source;

    final polygon = _curvedBandPolygon(
      width.toDouble(),
      height.toDouble(),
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

    final output = img.Image.from(source);
    final neutral = img.ColorRgb8(
      (_mean[0] * 255).round(),
      (_mean[1] * 255).round(),
      (_mean[2] * 255).round(),
    );

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (!_pointInPolygon(x + 0.5, y + 0.5, polygon)) {
          output.setPixel(x, y, neutral);
        }
      }
    }

    return output;
  }

  static List<_MaskPoint> _curvedBandPolygon(
    double width,
    double height,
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
    const samples = 48;
    final points = <_MaskPoint>[];

    final topStart = _MaskPoint(
      width * topLeftEdgeX,
      height * topLeftEdgeDepth,
    );
    final topControl = _MaskPoint(width / 2, height * topCurveDepth);
    final topEnd = _MaskPoint(
      width * topRightEdgeX,
      height * topRightEdgeDepth,
    );

    for (var i = 0; i <= samples; i++) {
      final t = i / samples;
      points.add(_quadratic(topStart, topControl, topEnd, t));
    }

    final bottomStart = _MaskPoint(
      width * bottomRightEdgeX,
      height * bottomRightEdgeDepth,
    );
    final bottomControl = _MaskPoint(width / 2, height * bottomCurveDepth);
    final bottomEnd = _MaskPoint(
      width * bottomLeftEdgeX,
      height * bottomLeftEdgeDepth,
    );

    for (var i = 0; i <= samples; i++) {
      final t = i / samples;
      points.add(_quadratic(bottomStart, bottomControl, bottomEnd, t));
    }

    return points;
  }

  static _MaskPoint _quadratic(
    _MaskPoint start,
    _MaskPoint control,
    _MaskPoint end,
    double t,
  ) {
    final oneMinusT = 1 - t;
    return _MaskPoint(
      oneMinusT * oneMinusT * start.x +
          2 * oneMinusT * t * control.x +
          t * t * end.x,
      oneMinusT * oneMinusT * start.y +
          2 * oneMinusT * t * control.y +
          t * t * end.y,
    );
  }

  static bool _pointInPolygon(double x, double y, List<_MaskPoint> polygon) {
    var inside = false;
    var j = polygon.length - 1;

    for (var i = 0; i < polygon.length; i++) {
      final pi = polygon[i];
      final pj = polygon[j];
      final intersects =
          ((pi.y > y) != (pj.y > y)) &&
          (x < (pj.x - pi.x) * (y - pi.y) / (pj.y - pi.y) + pi.x);
      if (intersects) inside = !inside;
      j = i;
    }

    return inside;
  }
}

class _MaskPoint {
  const _MaskPoint(this.x, this.y);

  final double x;
  final double y;
}
