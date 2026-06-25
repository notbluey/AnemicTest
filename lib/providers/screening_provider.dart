import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../models/screening_result.dart';
import '../models/screening_subject_data.dart';
import '../services/history_service.dart';
import '../services/preprocessing_service.dart';
import '../services/tflite_service.dart';

Map<String, Object> _prepareScreeningPayload(Map<String, Object> request) {
  final imageBytes = request['imageBytes'] as Uint8List;
  final cropX = request['cropX'] as int;
  final cropY = request['cropY'] as int;
  final cropWidth = request['cropWidth'] as int;
  final cropHeight = request['cropHeight'] as int;

  final croppedImage = PreprocessingService.cropImage(
    imageBytes,
    cropX,
    cropY,
    cropWidth,
    cropHeight,
    topLeftEdgeX: request['topLeftEdgeX'] as double,
    topLeftEdgeDepth: request['topLeftEdgeDepth'] as double,
    topRightEdgeX: request['topRightEdgeX'] as double,
    topRightEdgeDepth: request['topRightEdgeDepth'] as double,
    topCurveDepth: request['topCurveDepth'] as double,
    bottomLeftEdgeX: request['bottomLeftEdgeX'] as double,
    bottomLeftEdgeDepth: request['bottomLeftEdgeDepth'] as double,
    bottomRightEdgeX: request['bottomRightEdgeX'] as double,
    bottomRightEdgeDepth: request['bottomRightEdgeDepth'] as double,
    bottomCurveDepth: request['bottomCurveDepth'] as double,
  );
  final croppedPng = Uint8List.fromList(img.encodePng(croppedImage));
  final inputData = PreprocessingService.preprocessForModel(croppedImage);

  return {'croppedPngBytes': croppedPng, 'inputData': inputData};
}

/// Provider that orchestrates the entire anemia screening pipeline.
///
/// Manages state for: image capture → crop → preprocess → inference → result.
class ScreeningProvider extends ChangeNotifier {
  // ── State Fields ──────────────────────────────────────────────────────

  String? _capturedImagePath;
  Uint8List? _croppedImageBytes;
  Rect? _cropRect;
  bool _isProcessing = false;
  ScreeningResult? _result;
  String? _errorMessage;
  ScreeningSubjectData? _subjectData;
  bool _isResultSaved = false;

  // ── Getters ───────────────────────────────────────────────────────────

  String? get capturedImagePath => _capturedImagePath;
  Uint8List? get croppedImageBytes => _croppedImageBytes;
  Rect? get cropRect => _cropRect;
  bool get isProcessing => _isProcessing;
  ScreeningResult? get result => _result;
  String? get errorMessage => _errorMessage;
  ScreeningSubjectData? get subjectData => _subjectData;
  bool get isResultSaved => _isResultSaved;

  // ── Constants ─────────────────────────────────────────────────────────

  static const double _anemiaThreshold = 0.39;
  static const _uuid = Uuid();

  // ── Public Methods ────────────────────────────────────────────────────

  /// Sets the captured image path and clears previous results.
  void setImage(String path) {
    _capturedImagePath = path;
    _croppedImageBytes = null;
    _cropRect = null;
    _result = null;
    _isResultSaved = false;
    _errorMessage = null;
    notifyListeners();
  }

  void setSubjectData(ScreeningSubjectData data) {
    _subjectData = data;
    _capturedImagePath = null;
    _croppedImageBytes = null;
    _cropRect = null;
    _result = null;
    _isResultSaved = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Executes the full crop → preprocess → predict → save pipeline.
  ///
  /// The crop rectangle is specified in the original image's pixel coordinates.
  Future<void> cropAndPredict(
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
  }) async {
    if (_capturedImagePath == null) {
      _errorMessage = 'Tidak ada gambar yang ditangkap.';
      notifyListeners();
      return;
    }

    _isProcessing = true;
    _errorMessage = null;
    _result = null;
    notifyListeners();

    try {
      // 1. Read image file bytes
      final imageFile = File(_capturedImagePath!);
      final imageBytes = await imageFile.readAsBytes();

      // 2. Run the CPU-heavy image pipeline off the UI isolate to avoid
      // ANRs on the emulator while crop, resize, and normalization happen.
      final prepared = await compute(_prepareScreeningPayload, <String, Object>{
        'imageBytes': imageBytes,
        'cropX': cropX,
        'cropY': cropY,
        'cropWidth': cropWidth,
        'cropHeight': cropHeight,
        'topLeftEdgeX': topLeftEdgeX,
        'topLeftEdgeDepth': topLeftEdgeDepth,
        'topRightEdgeX': topRightEdgeX,
        'topRightEdgeDepth': topRightEdgeDepth,
        'topCurveDepth': topCurveDepth,
        'bottomLeftEdgeX': bottomLeftEdgeX,
        'bottomLeftEdgeDepth': bottomLeftEdgeDepth,
        'bottomRightEdgeX': bottomRightEdgeX,
        'bottomRightEdgeDepth': bottomRightEdgeDepth,
        'bottomCurveDepth': bottomCurveDepth,
      });

      // 3. Store crop rect for UI display
      _cropRect = Rect.fromLTWH(
        cropX.toDouble(),
        cropY.toDouble(),
        cropWidth.toDouble(),
        cropHeight.toDouble(),
      );

      // 4. Read prepared payload from the background isolate.
      _croppedImageBytes = prepared['croppedPngBytes'] as Uint8List;
      final inputData = prepared['inputData'] as Float32List;

      // 5. Run the trained EfficientNet-B0 TFLite model. Output index 1 is
      // P(Anemia); apply softmax only when the model returns logits.
      final probAnemia = await _predictAnemiaProbability(inputData);

      // 6. Determine label using threshold
      final label = probAnemia >= _anemiaThreshold ? 'Anemia' : 'Non-anemia';
      final confidence = label == 'Anemia' ? probAnemia : 1 - probAnemia;

      // 7. Save cropped image to app directory
      final appDir = await getApplicationDocumentsDirectory();
      final screenshotsDir = Directory('${appDir.path}/screening_images');
      if (!await screenshotsDir.exists()) {
        await screenshotsDir.create(recursive: true);
      }
      final resultId = _uuid.v4();
      final savedImagePath = '${screenshotsDir.path}/$resultId.png';
      await File(savedImagePath).writeAsBytes(_croppedImageBytes!);

      // 8. Create the result. The user explicitly saves it from the result
      // screen so history only contains confirmed records.
      final screeningResult = ScreeningResult(
        id: resultId,
        timestamp: DateTime.now(),
        label: label,
        confidence: confidence,
        imagePath: savedImagePath,
        probAnemia: probAnemia,
        identity: _subjectData?.identity,
        age: _subjectData?.age,
        sex: _subjectData?.sex,
        pregnancyStatus: _subjectData?.pregnancyStatus,
        validationMode: false,
      );

      _result = screeningResult;
      _isResultSaved = false;
    } catch (e) {
      _errorMessage = 'Gagal memproses gambar: $e';
      debugPrint('[ScreeningProvider] Error: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> saveCurrentResult() async {
    final currentResult = _result;
    if (currentResult == null || _isResultSaved) return;

    await HistoryService.instance.saveResult(currentResult);
    _isResultSaved = true;
    notifyListeners();
  }

  /// Resets all state to initial values.
  void reset() {
    _capturedImagePath = null;
    _croppedImageBytes = null;
    _cropRect = null;
    _isProcessing = false;
    _result = null;
    _isResultSaved = false;
    _errorMessage = null;
    _subjectData = null;
    notifyListeners();
  }

  Future<double> _predictAnemiaProbability(Float32List inputData) async {
    await TfliteService.instance.loadModel();
    final scores = TfliteService.instance.predict(inputData);
    return _anemiaProbability(scores);
  }

  double _anemiaProbability(List<double> scores) {
    if (scores.length != 2) {
      throw StateError(
        'Output model tidak valid. Ditemukan ${scores.length} nilai, wajib 2.',
      );
    }

    final nonAnemicScore = scores[0];
    final anemicScore = scores[1];
    final sum = nonAnemicScore + anemicScore;
    final alreadyProbabilities =
        nonAnemicScore >= 0 &&
        nonAnemicScore <= 1 &&
        anemicScore >= 0 &&
        anemicScore <= 1 &&
        (sum - 1.0).abs() <= 0.01;

    if (alreadyProbabilities) {
      return anemicScore.clamp(0.0, 1.0).toDouble();
    }

    final maxScore = nonAnemicScore > anemicScore
        ? nonAnemicScore
        : anemicScore;
    final e0 = math.exp(nonAnemicScore - maxScore);
    final e1 = math.exp(anemicScore - maxScore);
    return e1 / (e0 + e1);
  }
}
