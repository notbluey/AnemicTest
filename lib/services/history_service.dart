import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/screening_result.dart';

/// Singleton service for managing screening history using Hive.
class HistoryService {
  HistoryService._internal();

  static final HistoryService _instance = HistoryService._internal();

  /// Returns the singleton instance of [HistoryService].
  static HistoryService get instance => _instance;

  static const String _boxName = 'screening_history';

  Box<ScreeningResult>? _box;

  /// Opens the Hive box. Call once during app initialization.
  Future<void> init() async {
    if (_box != null && _box!.isOpen) return;
    _box = await Hive.openBox<ScreeningResult>(_boxName);
    debugPrint('[HistoryService] Box "$_boxName" opened.');
  }

  /// Ensures the box is open before performing operations.
  Box<ScreeningResult> get _openBox {
    if (_box == null || !_box!.isOpen) {
      throw StateError(
        '[HistoryService] Box belum dibuka. Panggil init() terlebih dahulu.',
      );
    }
    return _box!;
  }

  /// Saves a [ScreeningResult] to the history box.
  ///
  /// Uses the result's [id] as the Hive key for easy lookup/deletion.
  Future<void> saveResult(ScreeningResult result) async {
    await _openBox.put(result.id, result);
    debugPrint('[HistoryService] Result saved: ${result.id}');
  }

  /// Returns all screening results sorted by timestamp descending (newest first).
  List<ScreeningResult> getHistory() {
    final results = _openBox.values.toList();
    results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return results;
  }

  /// Deletes a single result by its [id].
  ///
  /// No-op if the id does not exist in the box.
  Future<void> deleteResult(String id) async {
    await _openBox.delete(id);
    debugPrint('[HistoryService] Result deleted: $id');
  }

  /// Clears all screening history.
  Future<void> clearHistory() async {
    await _openBox.clear();
    debugPrint('[HistoryService] All history cleared.');
  }
}
