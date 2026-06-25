import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

/// Singleton service for TFLite model inference.
///
/// Loads the anemia classification model from assets and provides
/// a [predict] method that accepts preprocessed input data and
/// returns model scores (2-element list: [non_anemic, anemic]).
class TfliteService {
  TfliteService._internal();

  static final TfliteService _instance = TfliteService._internal();

  /// Returns the singleton instance of [TfliteService].
  static TfliteService get instance => _instance;

  static const String _primaryModelPath = 'assets/model/anemia_b0_fp16.tflite';
  static const String _fallbackModelPath = 'assets/model/anemia_b0.tflite';
  static const List<int> _expectedInputShape = [1, 224, 224, 3];
  static const List<int> _expectedOutputShape = [1, 2];

  Interpreter? _interpreter;
  final List<Delegate> _delegates = [];
  bool _isInitialized = false;
  bool _loadAttempted = false;
  Object? _lastLoadError;
  String? _activeModelPath;

  /// Whether the model has been successfully loaded.
  bool get isInitialized => _isInitialized;
  String? get activeModelPath => _activeModelPath;

  /// Loads the TFLite model from assets.
  ///
  /// Call this once during app startup before any predictions.
  /// Safe to call multiple times — subsequent calls are no-ops.
  Future<void> loadModel() async {
    if (_isInitialized) return;
    if (_loadAttempted && _lastLoadError != null) {
      throw StateError('[TfliteService] Model tidak tersedia: $_lastLoadError');
    }

    try {
      _loadAttempted = true;
      _interpreter = await _loadFirstAvailableModel();
      _validateModelContract(_interpreter!);
      _isInitialized = true;
      _lastLoadError = null;
      debugPrint(
        '[TfliteService] Model loaded successfully: $_activeModelPath',
      );
    } catch (e) {
      _isInitialized = false;
      _lastLoadError = e;
      debugPrint('[TfliteService] Failed to load model: $e');
      rethrow;
    }
  }

  /// Runs inference on the given [inputData].
  ///
  /// [inputData] must be a Float32List of length 1×224×224×3 = 150528,
  /// already preprocessed with ImageNet normalization.
  ///
  /// Returns a `List<double>` with 2 elements: `[non_anemic, anemic]`.
  ///
  /// Throws if the model has not been loaded or inference fails.
  List<double> predict(Float32List inputData) {
    if (!_isInitialized || _interpreter == null) {
      throw StateError(
        '[TfliteService] Model belum dimuat. Panggil loadModel() terlebih dahulu.',
      );
    }

    try {
      // Reshape input into [1, 224, 224, 3]
      final input = inputData.reshape([1, 224, 224, 3]);

      // Prepare output buffer: [1, 2]
      final output = List.filled(1 * 2, 0.0).reshape([1, 2]);

      _interpreter!.run(input, output);

      // Extract the first (and only) batch result
      final rawLogits = (output[0] as List).cast<double>();
      return rawLogits;
    } catch (e) {
      debugPrint('[TfliteService] Prediction failed: $e');
      rethrow;
    }
  }

  Future<Interpreter> _loadFirstAvailableModel() async {
    final primaryErrors = <Object>[];

    for (final attempt in _primaryModelAttempts()) {
      try {
        final interpreter = await Interpreter.fromAsset(
          _primaryModelPath,
          options: attempt.options,
        );
        _activeModelPath = '$_primaryModelPath (${attempt.name})';
        _delegates.addAll(attempt.delegates);
        return interpreter;
      } catch (e) {
        for (final delegate in attempt.delegates) {
          delegate.delete();
        }
        primaryErrors.add('${attempt.name}: $e');
        debugPrint('[TfliteService] Primary FP16 ${attempt.name} failed: $e');
      }
    }

    try {
      final interpreter = await Interpreter.fromAsset(
        _fallbackModelPath,
        options: InterpreterOptions()..threads = 4,
      );
      _activeModelPath = _fallbackModelPath;
      return interpreter;
    } catch (fallbackError) {
      throw StateError(
        'Tidak dapat memuat model TFLite. '
        'Primary: ${primaryErrors.join(' | ')}; fallback: $fallbackError',
      );
    }
  }

  List<_ModelLoadAttempt> _primaryModelAttempts() {
    final attempts = <_ModelLoadAttempt>[];

    final xnnpackOptions = XNNPackDelegateOptions(numThreads: 4);
    final xnnpackDelegate = XNNPackDelegate(options: xnnpackOptions);
    xnnpackOptions.delete();
    attempts.add(
      _ModelLoadAttempt(
        name: 'XNNPACK delegate',
        options: InterpreterOptions()
          ..threads = 4
          ..addDelegate(xnnpackDelegate),
        delegates: [xnnpackDelegate],
      ),
    );

    if (Platform.isAndroid) {
      attempts.add(
        _ModelLoadAttempt(
          name: 'NNAPI',
          options: InterpreterOptions()
            ..threads = 4
            ..useNnApiForAndroid = true,
        ),
      );
    }

    attempts.add(
      _ModelLoadAttempt(
        name: 'CPU',
        options: InterpreterOptions()..threads = 4,
      ),
    );

    return attempts;
  }

  void _validateModelContract(Interpreter interpreter) {
    final inputTensor = interpreter.getInputTensor(0);
    final outputTensor = interpreter.getOutputTensor(0);

    if (!_sameShape(inputTensor.shape, _expectedInputShape)) {
      throw StateError(
        'Shape input model tidak sesuai. '
        'Ditemukan ${inputTensor.shape}, wajib $_expectedInputShape.',
      );
    }

    if (!_sameShape(outputTensor.shape, _expectedOutputShape)) {
      throw StateError(
        'Shape output model tidak sesuai. '
        'Ditemukan ${outputTensor.shape}, wajib $_expectedOutputShape.',
      );
    }

    if (inputTensor.type != TensorType.float32 &&
        inputTensor.type != TensorType.float16) {
      throw StateError(
        'Tipe input model tidak didukung: ${inputTensor.type}. '
        'Gunakan float32 atau float16.',
      );
    }

    if (outputTensor.type != TensorType.float32 &&
        outputTensor.type != TensorType.float16) {
      throw StateError(
        'Tipe output model tidak didukung: ${outputTensor.type}. '
        'Gunakan float32 atau float16.',
      );
    }

    debugPrint(
      '[TfliteService] Contract OK: '
      'input=${inputTensor.shape}/${inputTensor.type}, '
      'output=${outputTensor.shape}/${outputTensor.type}',
    );
  }

  bool _sameShape(List<int> actual, List<int> expected) {
    if (actual.length != expected.length) return false;
    for (var i = 0; i < expected.length; i++) {
      if (actual[i] != expected[i]) return false;
    }
    return true;
  }

  /// Releases the interpreter resources.
  void dispose() {
    _interpreter?.close();
    for (final delegate in _delegates) {
      delegate.delete();
    }
    _delegates.clear();
    _interpreter = null;
    _isInitialized = false;
    _loadAttempted = false;
    _lastLoadError = null;
    _activeModelPath = null;
    debugPrint('[TfliteService] Interpreter disposed.');
  }
}

class _ModelLoadAttempt {
  const _ModelLoadAttempt({
    required this.name,
    required this.options,
    this.delegates = const [],
  });

  final String name;
  final InterpreterOptions options;
  final List<Delegate> delegates;
}
