// provider/provider.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../database/database.dart';

// class PalmScanProvider with ChangeNotifier {
//   final DatabaseHelper _dbHelper = DatabaseHelper.instance;
//   List<Map<String, dynamic>> _scanHistory = [];
//   List<Map<String, dynamic>> get scanHistory => _scanHistory;

//   PalmScanProvider() {
//     _initialize();
//   }

//   Future<void> _initialize() async {
//     await loadHistory();
//   }

//   Future<void> loadHistory() async {
//     try {
//       _scanHistory = await _dbHelper.getAllAnalysis();
//       notifyListeners();
//     } catch (e) {
//       debugPrint('Error loading history: $e');
//       _scanHistory = [];
//       notifyListeners();
//     }
//   }

//   Future<void> saveScan(
//       String name,
//       Uint8List image,
//       String result, {
//         String? readingType,
//         double? confidence,
//         String? mainFeatures,
//       }) async {
//     try {
//       final directory = await getApplicationDocumentsDirectory();
//       final imagePath = '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
//       await File(imagePath).writeAsBytes(image);

//       final timestamp = DateTime.now().millisecondsSinceEpoch;

//       await _dbHelper.insertAnalysis({
//         DatabaseHelper.columnName: name,
//         DatabaseHelper.columnImagePath: imagePath,
//         DatabaseHelper.columnResult: result,
//         DatabaseHelper.columnTimestamp: timestamp,
//         DatabaseHelper.columnReadingType: readingType ?? 'General Reading',
//         DatabaseHelper.columnConfidence: confidence?.toDouble(),
//         DatabaseHelper.columnMainFeatures: mainFeatures ?? 'Not specified',
//       });

//       _scanHistory = await _dbHelper.getAllAnalysis();
//       notifyListeners();
//     } catch (e) {
//       debugPrint('Error saving scan: $e');
//       rethrow;
//     }
//   }

//   double getOverallAverageConfidence() {
//     if (_scanHistory.isEmpty) return 0.0;

//     double totalConfidence = 0.0;
//     int count = 0;

//     for (var entry in _scanHistory) {
//       final dynamic rawConfidence = entry[DatabaseHelper.columnConfidence];
//       double confidence = 0.0;

//       if (rawConfidence is num) {
//         confidence = rawConfidence.toDouble();
//       } else if (rawConfidence is String) {
//         confidence = double.tryParse(rawConfidence) ?? 0.0;
//       }

//       totalConfidence += confidence.clamp(0.0, 1.0);
//       count++;
//     }

//     return count > 0 ? totalConfidence / count : 0.0;
//   }

//   Future<Uint8List?> getScanImage(int id) async {
//     return await _dbHelper.getAnalysisImage(id);
//   }

//   Future<void> deleteScan(int id) async {
//     await _dbHelper.deleteAnalysis(id);
//     await loadHistory();
//   }

//   Map<String, int> getReadingTypeCount() {
//     final typeCounts = <String, int>{};

//     for (final entry in _scanHistory) {
//       final resultJson = entry[DatabaseHelper.columnResult] as String;
//       try {
//         final result = jsonDecode(resultJson);
//         final type = result['reading_type'] ?? 'General Reading';
//         typeCounts.update(type, (count) => count + 1, ifAbsent: () => 1);
//       } catch (e) {
//         debugPrint('Error parsing result JSON: $e');
//         final type = entry[DatabaseHelper.columnReadingType] as String? ?? 'General Reading';
//         typeCounts.update(type, (count) => count + 1, ifAbsent: () => 1);
//       }
//     }

//     return typeCounts;
//   }

//   Map<String, double> getAverageConfidenceByType() {
//     final Map<String, List<double>> typeConfidences = {};

//     for (var entry in _scanHistory) {
//       final type = entry[DatabaseHelper.columnReadingType] as String? ?? 'General Reading';
//       final confidence = entry[DatabaseHelper.columnConfidence] as double? ?? 0.0;

//       if (!typeConfidences.containsKey(type)) {
//         typeConfidences[type] = [];
//       }
//       typeConfidences[type]!.add(confidence);
//     }

//     final Map<String, double> averageConfidences = {};
//     typeConfidences.forEach((type, confidences) {
//       final total = confidences.reduce((a, b) => a + b);
//       averageConfidences[type] = total / confidences.length;
//     });

//     final sortedEntries = averageConfidences.entries.toList()
//       ..sort((a, b) => b.value.compareTo(a.value));

//     return Map.fromEntries(sortedEntries);
//   }

//   Map<String, int> getMainFeaturesCount() {
//     final Map<String, int> featuresCounts = {};

//     for (var entry in _scanHistory) {
//       final features = entry[DatabaseHelper.columnMainFeatures] as String? ?? 'Not specified';
//       featuresCounts[features] = (featuresCounts[features] ?? 0) + 1;
//     }

//     return featuresCounts;
//   }
// }


class PalmScanProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Map<String, dynamic>> _scanHistory = [];
  List<Map<String, dynamic>> get scanHistory => _scanHistory;

  PalmScanProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      _scanHistory = await _dbHelper.getAllAnalysis();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading history: $e');
      _scanHistory = [];
      notifyListeners();
    }
  }

  Future<void> saveScan(
    String name,
    Uint8List image,
    String result, {
    String? readingType,
    double? confidence,
    String? mainFeatures,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath =
          '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(imagePath).writeAsBytes(image);

      final timestamp = DateTime.now().millisecondsSinceEpoch;

      await _dbHelper.insertAnalysis({
        DatabaseHelper.columnName: name,
        DatabaseHelper.columnImagePath: imagePath,
        DatabaseHelper.columnResult: result,
        DatabaseHelper.columnTimestamp: timestamp,
        DatabaseHelper.columnReadingType: readingType ?? 'General Reading',
        DatabaseHelper.columnConfidence: confidence?.toDouble(),
        DatabaseHelper.columnMainFeatures: mainFeatures ?? 'Not specified',
      });

      _scanHistory = await _dbHelper.getAllAnalysis();
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving scan: $e');
      rethrow;
    }
  }

  double getOverallAverageConfidence() {
    if (_scanHistory.isEmpty) return 0.0;

    double totalConfidence = 0.0;
    int count = 0;

    for (var entry in _scanHistory) {
      final dynamic rawConfidence = entry[DatabaseHelper.columnConfidence];
      double confidence = 0.0;

      if (rawConfidence is num) {
        confidence = rawConfidence.toDouble();
      } else if (rawConfidence is String) {
        confidence = double.tryParse(rawConfidence) ?? 0.0;
      }

      totalConfidence += confidence.clamp(0.0, 1.0);
      count++;
    }

    return count > 0 ? totalConfidence / count : 0.0;
  }

  Future<Uint8List?> getScanImage(int id) async {
    return await _dbHelper.getAnalysisImage(id);
  }

  Future<void> deleteScan(int id) async {
    await _dbHelper.deleteAnalysis(id);
    await loadHistory();
  }

  Map<String, int> getReadingTypeCount() {
    final typeCounts = <String, int>{};

    for (final entry in _scanHistory) {
      final resultJson = entry[DatabaseHelper.columnResult] as String;
      try {
        final result = jsonDecode(resultJson);
        final type = result['reading_type'] ?? 'General Reading';
        typeCounts.update(type, (count) => count + 1, ifAbsent: () => 1);
      } catch (e) {
        debugPrint('Error parsing result JSON: $e');
        final type = entry[DatabaseHelper.columnReadingType] as String? ??
            'General Reading';
        typeCounts.update(type, (count) => count + 1, ifAbsent: () => 1);
      }
    }

    return typeCounts;
  }

  Map<String, double> getAverageConfidenceByType() {
    final Map<String, List<double>> typeConfidences = {};

    for (var entry in _scanHistory) {
      final type =
          entry[DatabaseHelper.columnReadingType] as String? ?? 'General Reading';

      // 🟢 FIXED: handle num and string values for confidence
      final raw = entry[DatabaseHelper.columnConfidence];
      double confidence = 0.0;
      if (raw is num) {
        confidence = raw.toDouble();
      } else if (raw is String) {
        confidence = double.tryParse(raw) ?? 0.0;
      }

      if (!typeConfidences.containsKey(type)) {
        typeConfidences[type] = [];
      }
      typeConfidences[type]!.add(confidence);
    }

    final Map<String, double> averageConfidences = {};
    typeConfidences.forEach((type, confidences) {
      final total = confidences.reduce((a, b) => a + b);
      averageConfidences[type] = total / confidences.length;
    });

    final sortedEntries = averageConfidences.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(sortedEntries);
  }

  Map<String, int> getMainFeaturesCount() {
    final Map<String, int> featuresCounts = {};

    for (var entry in _scanHistory) {
      final features =
          entry[DatabaseHelper.columnMainFeatures] as String? ?? 'Not specified';
      featuresCounts[features] = (featuresCounts[features] ?? 0) + 1;
    }

    return featuresCounts;
  }
}
