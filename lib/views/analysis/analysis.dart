import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:palmreaderapp/models/model.dart';
import 'package:palmreaderapp/views/mainscrens/mainscreen.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;

import '../../provider/provider.dart';

class PalmAnalysisScreen extends StatefulWidget {
  const PalmAnalysisScreen({super.key});

  // UI Theme Colors & Styles
  static const Color _scaffoldBackgroundColor = Color(0xFFF8F9FA);
  static const Color _appBarBackgroundColor = Colors.white;
  static const Color _primaryColor = Color(0xFF9C27B0); // Purple for palmistry
  static const Color _accentColor = Color(0xFF6A1B9A); // Darker purple
  static const Color _cardBackgroundColor = Colors.white;
  static const Color _textColorPrimary = Color(0xFF2D3748);
  static const Color _textColorSecondary = Color(0xFF718096);
  static const Color _shadowColor = Color(0xFFE2E8F0);

  // Reading type colors
  static const Map<String, Color> _readingColors = {
    'life_line': Color(0xFF4CAF50), // Green
    'heart_line': Color(0xFFE91E63), // Pink
    'fate_line': Color(0xFF2196F3), // Blue
    'head_line': Color(0xFF9C27B0), // Purple
    'sun_line': Color(0xFFFFC107), // Amber
    'health_line': Color(0xFF009688), // Teal
    'money_line': Color(0xFF795548), // Brown
    'travel_line': Color(0xFF3F51B5), // Indigo
    'marriage_line': Color(0xFFD81B60), // Deep Pink
    'children_line': Color(0xFF00ACC1), // Cyan
    'general': Color(0xFF9E9E9E), // Grey
  };

  // Predefined list of distinct colors for unknown reading types
  static const List<Color> _distinctColors = [
    Color(0xFFE57373),
    Color(0xFFF06292),
    Color(0xFFBA68C8),
    Color(0xFF9575CD),
    Color(0xFF7986CB),
    Color(0xFF64B5F6),
    Color(0xFF4FC3F7),
    Color(0xFF4DD0E1),
    Color(0xFF4DB6AC),
    Color(0xFF81C784),
    Color(0xFFAED581),
    Color(0xFFFF8A65),
    Color(0xFFA1887F),
    Color(0xFF90A4AE),
  ];

  @override
  State<PalmAnalysisScreen> createState() => _PalmAnalysisScreenState();
}

class _PalmAnalysisScreenState extends State<PalmAnalysisScreen> {
  final String apiKey = 'AIzaSyBb3zlhns69XVf0rIkRV1_nbwSU-C4WiEk';
  final ImagePicker _picker = ImagePicker();
  Uint8List? _selectedImageBytes;
  
  String? _errorMessage;
  Future<void> _takePhoto() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
      );
      if (pickedFile != null) {
        log('Image selected: ${pickedFile.path}');
        final bytes = await File(pickedFile.path).readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          
          _errorMessage = null;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  MainScreen(initialImageBytes: _selectedImageBytes),
            ),
          );
        });
        
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to take photo: ${e.toString()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PalmAnalysisScreen._scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: PalmAnalysisScreen._appBarBackgroundColor,
        elevation: 1.5,
        shadowColor: PalmAnalysisScreen._shadowColor.withAlpha(
          (0.9 * 255).toInt(),
        ),
        title: const Text(
          'Palm Reading Analysis',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: PalmAnalysisScreen._textColorPrimary,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(
          color: PalmAnalysisScreen._textColorPrimary,
        ),
      ),
      body: Consumer<PalmScanProvider>(
        builder: (context, provider, child) {
          if (provider.scanHistory.isEmpty) {
            return _buildEmptyState(context);
          }

          final readingData = provider.getReadingTypeCount();
          final totalScans = provider.scanHistory.length;
          final averageConfidence = provider.getOverallAverageConfidence();
          final featuresData = provider.getMainFeaturesCount();
          final avgConfidenceByType = provider.getAverageConfidenceByType();

          return SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            padding:  EdgeInsets.only(left: 16, top: 5, right: 16, bottom: MediaQuery.of(context).padding.bottom ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader("Statistics", Icons.analytics_outlined),
                _buildSummaryCards(
                  totalScans,
                  readingData.length,
                  averageConfidence,
                ),
                const SizedBox(height: 16),
                _buildSectionHeader(
                  "Reading Types",
                  Icons.pie_chart_outline_rounded,
                ),
                SizedBox(
                  height: 230,
                  child: _buildReadingPieChart(readingData),
                ),
                const SizedBox(height: 14),
                _buildSectionHeader("Main Features", Icons.handshake_outlined),
                SizedBox(
                  height: 200,
                  child: _buildFeaturesBarChart(featuresData),
                ),
                const SizedBox(height: 16),
                _buildSectionHeader(
                  "Reading Insights",
                  Icons.psychology_outlined,
                ),
                _buildStatisticalReadingInsights(
                  readingData,
                  avgConfidenceByType,
                ),
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
  }

  // Helper Widgets
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.park_outlined,
              size: 90,
              color: PalmAnalysisScreen._textColorSecondary.withAlpha(
                (0.6 * 255).toInt(),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Palm Readings Available',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: PalmAnalysisScreen._textColorPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Scan some palms to unlock your analysis dashboard and track readings over time.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: PalmAnalysisScreen._textColorSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                _takePhoto();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: PalmAnalysisScreen._primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Scan a Palm'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
      child: Row(
        children: [
          Icon(icon, color: PalmAnalysisScreen._accentColor, size: 22),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: PalmAnalysisScreen._textColorPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(
    int totalScans,
    int uniqueReadingTypes,
    double averageConfidence,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      title: "Total Readings",
                      value: totalScans.toString(),
                      icon: Icons.park_outlined,
                      color: PalmAnalysisScreen._primaryColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSummaryCard(
                      title: "Reading Types",
                      value: uniqueReadingTypes.toString(),
                      icon: Icons.psychology_outlined,
                      color: PalmAnalysisScreen._readingColors['heart_line']!,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildSummaryCard(
                title: "Avg Confidence",
                value: '${(averageConfidence * 100).toStringAsFixed(0)}%',
                icon: Icons.verified_outlined,
                color: PalmAnalysisScreen._readingColors['life_line']!,
              ),
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: "Total Readings",
                  value: totalScans.toString(),
                  icon: Icons.park_outlined,
                  color: PalmAnalysisScreen._primaryColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  title: "Reading Types",
                  value: uniqueReadingTypes.toString(),
                  icon: Icons.psychology_outlined,
                  color: PalmAnalysisScreen._readingColors['heart_line']!,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  title: "Avg Confidence",
                  value: '${(averageConfidence * 100).toStringAsFixed(0)}%',
                  icon: Icons.verified_outlined,
                  color: PalmAnalysisScreen._readingColors['life_line']!,
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shadowColor: PalmAnalysisScreen._shadowColor.withAlpha(
        (0.8 * 255).toInt(),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: PalmAnalysisScreen._cardBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: PalmAnalysisScreen._textColorSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color.withAlpha((0.17 * 255).toInt()),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: PalmAnalysisScreen._textColorPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadingPieChart(Map<String, int> readingData) {
    if (readingData.isEmpty) {
      return Center(
        child: Text(
          "No reading data available",
          style: TextStyle(color: PalmAnalysisScreen._textColorSecondary),
        ),
      );
    }

    final displayTypes = _groupSmallTypes(readingData, maxItems: 7);
    final total = displayTypes.fold(0, (sum, entry) => sum + entry.value);

    return Card(
      elevation: 3,
      shadowColor: PalmAnalysisScreen._shadowColor.withAlpha(
        (0.7 * 255).toInt(),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: PalmAnalysisScreen._cardBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 55,
                    sections: displayTypes.map((entry) {
                      final percentage = (entry.value / total) * 100;
                      return PieChartSectionData(
                        value: entry.value.toDouble(),
                        color: _getReadingColor(entry.key),
                        title: '${percentage ~/ 1}%',
                        radius: 25,
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Expanded(
                child: SizedBox(
                  height: 180,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: displayTypes.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: _getReadingColor(entry.key),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${_capitalizeFirstLetter(entry.key.replaceAll('_', ' '))} (${entry.value})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        PalmAnalysisScreen._textColorSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturesBarChart(Map<String, int> featuresData) {
    if (featuresData.isEmpty) {
      return Center(
        child: Text(
          "No features data available",
          style: TextStyle(color: PalmAnalysisScreen._textColorSecondary),
        ),
      );
    }

    final sortedFeatures = featuresData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final displayFeatures = sortedFeatures.take(5).toList();
    final maxCount = displayFeatures.isNotEmpty
        ? displayFeatures.first.value
        : 0;

    return Card(
      elevation: 3,
      shadowColor: PalmAnalysisScreen._shadowColor.withAlpha(
        (0.7 * 255).toInt(),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: PalmAnalysisScreen._cardBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxCount.toDouble(),
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                tooltipBgColor: Colors.white,
                tooltipPadding: const EdgeInsets.all(8),
                tooltipMargin: 8,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final feature = displayFeatures[groupIndex].key;
                  return BarTooltipItem(
                    '$feature\n${rod.toY.toInt()} readings',
                    TextStyle(
                      color: PalmAnalysisScreen._textColorPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index >= 0 && index < displayFeatures.length) {
                      final feature = displayFeatures[index].key;
                      return Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          _capitalizeFirstLetter(feature.split(' ').first),
                          style: TextStyle(
                            fontSize: 10,
                            color: PalmAnalysisScreen._textColorSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }
                    return const Text('');
                  },
                  reservedSize: 38,
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: maxCount > 5 ? (maxCount / 5).ceilToDouble() : 1,
                  getTitlesWidget: (value, meta) {
                    if (value == meta.max) {
                      return const Text('');
                    }
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(
                        fontSize: 10,
                        color: PalmAnalysisScreen._textColorSecondary,
                      ),
                    );
                  },
                  reservedSize: 28,
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxCount > 5
                  ? (maxCount / 5).ceilToDouble()
                  : 1,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: PalmAnalysisScreen._shadowColor.withAlpha(
                    51,
                  ), // 20% opacity
                  strokeWidth: 1,
                );
              },
            ),
            borderData: FlBorderData(show: false),
            barGroups: displayFeatures.asMap().entries.map((entry) {
              final index = entry.key;
              final feature = entry.value;
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: feature.value.toDouble(),
                    color: _getFeatureColor(index),
                    width: 20,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(4),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticalReadingInsights(
    Map<String, int> readingData,
    Map<String, double> confidenceByType,
  ) {
    final totalReadings = readingData.values.fold(0, (sum, item) => sum + item);
    if (totalReadings == 0) {
      return Center(
        child: Text(
          "No data available for analysis",
          style: TextStyle(color: PalmAnalysisScreen._textColorSecondary),
        ),
      );
    }

    final sortedTypes = readingData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topTypes = sortedTypes.take(3).toList();

    return Card(
      elevation: 3,
      shadowColor: PalmAnalysisScreen._shadowColor.withAlpha(
        (0.8 * 255).toInt(),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: PalmAnalysisScreen._cardBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reading Analysis Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: PalmAnalysisScreen._textColorPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Based on $totalReadings readings, here are the predominant patterns observed:',
              style: TextStyle(
                fontSize: 14,
                color: PalmAnalysisScreen._textColorSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            ...topTypes.map((type) {
              final percentage = (type.value / totalReadings * 100)
                  .toStringAsFixed(1);
              final confidence = (confidenceByType[type.key] ?? 0.0) * 100;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _getReadingColor(type.key),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_capitalizeFirstLetter(type.key.replaceAll('_', ' '))} ($percentage%)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: PalmAnalysisScreen._textColorPrimary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Confidence: ${confidence.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 13,
                        color: PalmAnalysisScreen._textColorSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getReadingInsight(type.key, type.value, totalReadings),
                      style: TextStyle(
                        fontSize: 14,
                        color: PalmAnalysisScreen._textColorSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (sortedTypes.length > 3) ...[
              const SizedBox(height: 8),
              Text(
                'Other observed reading types: ${sortedTypes.sublist(3).map((e) => '${_capitalizeFirstLetter(e.key.replaceAll('_', ' '))} (${(e.value / totalReadings * 100).toStringAsFixed(1)}%)').join(', ')}',
                style: TextStyle(
                  fontSize: 13,
                  color: PalmAnalysisScreen._textColorSecondary.withAlpha(
                    179,
                  ), // 70% opacity
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Helper Methods
  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  Color _getReadingColor(String type) {
    final normalized = _normalizeTypeName(type);

    // First try exact match
    if (PalmAnalysisScreen._readingColors.containsKey(normalized)) {
      return PalmAnalysisScreen._readingColors[normalized]!;
    }

    // If not found, use a consistent color from predefined distinct colors
    return _getConsistentColorForType(normalized);
  }

  Color _getConsistentColorForType(String type) {
    // Use the hash code to get a consistent index for the type
    final hash = type.hashCode;
    final index = hash.abs() % PalmAnalysisScreen._distinctColors.length;
    return PalmAnalysisScreen._distinctColors[index];
  }

  Color _getFeatureColor(int index) {
    const List<Color> featureColors = [
      Color(0xFF9C27B0), // Purple
      Color(0xFF2196F3), // Blue
      Color(0xFFE91E63), // Pink
      Color(0xFF4CAF50), // Green
      Color(0xFFFFC107), // Amber
    ];
    return featureColors[index % featureColors.length];
  }

  String _normalizeTypeName(String type) {
    final lower = type.toLowerCase();

    // Handle common variations
    if (lower.contains('life')) return 'life_line';
    if (lower.contains('heart')) return 'heart_line';
    if (lower.contains('fate')) return 'fate_line';
    if (lower.contains('head')) return 'head_line';
    if (lower.contains('sun')) return 'sun_line';
    if (lower.contains('health')) return 'health_line';
    if (lower.contains('money')) return 'money_line';
    if (lower.contains('travel')) return 'travel_line';
    if (lower.contains('marriage')) return 'marriage_line';
    if (lower.contains('children')) return 'children_line';
    if (lower.contains('general')) return 'general';

    // Return lowercase version for exact matches
    return PalmAnalysisScreen._readingColors.containsKey(lower)
        ? lower
        : type.toLowerCase();
  }

  List<MapEntry<String, int>> _groupSmallTypes(
    Map<String, int> types, {
    int maxItems = 5,
  }) {
    final sorted = types.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sorted.length <= maxItems) return sorted;

    final mainTypes = sorted.sublist(0, maxItems - 1);
    final othersCount = sorted
        .sublist(maxItems - 1)
        .fold(0, (sum, entry) => sum + entry.value);

    final result = <MapEntry<String, int>>[];
    result.addAll(mainTypes);
    result.add(MapEntry('others', othersCount));

    return result;
  }

  String _getReadingInsight(String type, int count, int total) {
    final percentage = (count / total * 100).round();
    final normalized = _normalizeTypeName(type);

    switch (normalized) {
      case 'life_line':
        return '$percentage% of your readings focus on the life line, which represents vitality and life path. This suggests a strong interest in longevity and life purpose.';
      case 'heart_line':
        return '$percentage% of readings analyze the heart line, indicating emotional patterns and relationships. This shows a focus on matters of the heart.';
      case 'fate_line':
        return '$percentage% of readings examine the fate line, reflecting career and life direction. This indicates interest in destiny and professional paths.';
      case 'head_line':
        return '$percentage% of readings look at the head line, representing intellect and thinking style. This suggests curiosity about mental processes.';
      case 'sun_line':
        return '$percentage% of readings consider the sun line, associated with fame and success. This reveals interest in achievement and recognition.';
      case 'health_line':
        return '$percentage% of readings focus on the health line, showing wellness patterns. This indicates concern about physical wellbeing.';
      case 'money_line':
        return '$percentage% of readings analyze financial aspects, suggesting interest in wealth and prosperity.';
      case 'travel_line':
        return '$percentage% of readings look at travel indications, showing interest in journeys and adventures.';
      case 'marriage_line':
        return '$percentage% of readings examine relationship indicators, focusing on romantic partnerships.';
      case 'children_line':
        return '$percentage% of readings analyze family and children indicators, showing interest in parenthood.';
      default:
        return '$percentage% of readings are general palmistry analyses, providing overall insights.';
    }
  }
}
