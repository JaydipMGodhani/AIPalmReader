// models/model.dart
import 'package:flutter/cupertino.dart';

class PalmScanResult {
  final String readingType; // e.g., "Life Line", "Heart Line", "Fate Line"
  final double confidence;
  final String description;
  final List<String> mainFeatures;
  final List<String> personalityTraits;
  final List<String> futurePredictions;

  // Reading details
  final String? dominantFeatures;
  final String? specialMarkings;
  final String? handShape;
  final String? intensity;
  final String? timeFrame;

  PalmScanResult({
    required this.readingType,
    required double confidence,
    required this.description,
    required this.mainFeatures,
    required this.personalityTraits,
    required this.futurePredictions,
    this.dominantFeatures,
    this.specialMarkings,
    this.handShape,
    this.intensity,
    this.timeFrame,
  }) : confidence = normalizeConfidence(confidence);

  String? get readingIntensity => intensity;

  static double normalizeConfidence(dynamic confidence) {
    try {
      if (confidence == null) return 0.0;

      if (confidence is String) {
        final cleaned = confidence.replaceAll('%', '').trim();
        final parsed = double.tryParse(cleaned) ?? 0.0;
        return (parsed > 1.0 ? parsed / 100.0 : parsed).clamp(0.0, 1.0);
      }

      final num numericValue = confidence is num
          ? confidence
          : double.tryParse(confidence.toString()) ?? 0.0;

      double value = numericValue.toDouble();
      if (value > 1.0) value = value / 100.0;
      return value.clamp(0.0, 1.0);
    } catch (e) {
      debugPrint('Error normalizing confidence: $e');
      return 0.0;
    }
  }

  factory PalmScanResult.fromJson(Map<String, dynamic> json) {
    return PalmScanResult(
      readingType: json['reading_type'] as String? ?? 'General Reading',
      confidence: json['confidence'] is num
          ? json['confidence'].toDouble()
          : 0.0,
      description: json['description'] as String? ?? 'No description available',
      mainFeatures: (json['main_features'] as List<dynamic>?)
          ?.map((item) => item.toString())
          .toList() ?? ['No main features identified'],
      personalityTraits: (json['personality_traits'] as List<dynamic>?)
          ?.map((item) => item.toString())
          .toList() ?? ['No personality traits identified'],
      futurePredictions: (json['future_predictions'] as List<dynamic>?)
          ?.map((item) => item.toString())
          .toList() ?? ['No future predictions'],
      dominantFeatures: json['dominant_features'] as String?,
      specialMarkings: json['special_markings'] as String?,
      handShape: json['hand_shape'] as String?,
      intensity: json['intensity'] as String?,
      timeFrame: json['time_frame'] as String?,
    );
  }
}