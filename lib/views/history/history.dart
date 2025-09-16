import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../database/database.dart';
import '../../models/model.dart';
import '../../provider/provider.dart';

class PalmScanHistoryScreen extends StatelessWidget {
  const PalmScanHistoryScreen({super.key});

  // Color constants
  static const Color _scaffoldBackgroundColor = Color(0xFFF8F9FA);
  static const Color _appBarBackgroundColor = Colors.white;
  static const Color _primaryColor = Color(0xFF6A1B9A); // Brown tone for palm reading
  static const Color _accentColor = Color(0xFF3E2723); // Darker brown
  static const Color _cardBackgroundColor = Colors.white;
  static const Color _textColorPrimary = Color(0xFF2C3E50);
  static const Color _textColorSecondary = Color(0xFF7F8C8D);
  static const Color _iconColorActive = _primaryColor;
  static const Color _iconColorInactive = Color(0xFFBDC3C7);
  static const Color _errorColor = Color(0xFFE74C3C);
  static const Color _shadowColor = Color(0xFFE0E0E0);

  // Reading type colors palette
  static const List<Color> _typeColors = [
    Color(0xFF5D4037), // Brown
    Color(0xFFD32F2F), // Red
    Color(0xFF0288D1), // Blue
    Color(0xFF7B1FA2), // Purple
    Color(0xFF2E7D32), // Green
    Color(0xFFF57C00), // Orange
    Color(0xFFC2185B), // Pink
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: _appBarBackgroundColor,
        elevation: 2,
        shadowColor: _shadowColor.withValues(alpha: 0.7),
        iconTheme: const IconThemeData(color: _textColorPrimary),
        centerTitle: true,
        title: const Text(
          'Palm Scan History',
          style: TextStyle(
            color: _textColorPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_rounded, color: _iconColorActive),
            onPressed: () => _showAnalytics(context),
            tooltip: 'View Analytics',
          ),
        ],
      ),
      body: Consumer<PalmScanProvider>(
        builder: (context, provider, child) {
          if (provider.scanHistory.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.park_outlined, // You might need to add this icon to your project
                    size: 80,
                    color: _iconColorInactive,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'No Palm Scans Yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: _textColorPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Scan palms to see reading history here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: _textColorSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  physics: BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: provider.scanHistory.length,
                  itemBuilder: (context, index) {
                    final entry = provider.scanHistory[index];
                    return FutureBuilder<Uint8List?>(
                      future: provider.getScanImage(entry[DatabaseHelper.columnId] as int),
                      builder: (context, snapshot) {
                        return _buildHistoryCard(
                          context,
                          entry,
                          snapshot.data,
                          snapshot.connectionState == ConnectionState.waiting,
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 0),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(
      BuildContext context,
      Map<String, dynamic> entry,
      Uint8List? imageBytes,
      bool isLoading,
      ) {
    final result = jsonDecode(entry[DatabaseHelper.columnResult] as String);
    final scan = PalmScanResult.fromJson(result);
    final timestamp = DateTime.fromMillisecondsSinceEpoch(
      entry[DatabaseHelper.columnTimestamp] as int,
    );

    final formattedReadingType = scan.readingType.isNotEmpty
        ? scan.readingType[0].toUpperCase() + scan.readingType.substring(1)
        : scan.readingType;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shadowColor: _shadowColor.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: _cardBackgroundColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetails(context, entry, scan, imageBytes),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _scaffoldBackgroundColor,
                ),
                child: isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: _primaryColor,
                    strokeWidth: 3,
                  ),
                )
                    : (imageBytes != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    imageBytes,
                    width: 85,
                    height: 85,
                    fit: BoxFit.cover,
                  ),
                )
                    : Center(
                  child: Icon(
                    Icons.park_outlined, // Custom palm icon
                    size: 36,
                    color: _iconColorInactive,
                  ),
                )),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formattedReadingType,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: _textColorPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _primaryColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${(scan.confidence * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: _primaryColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: _textColorSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            DateFormat('MMM d, hh:mm a').format(timestamp),
                            style: TextStyle(
                              color: _textColorSecondary,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildQuickMetric(
                            'Main Features',
                            scan.mainFeatures.join(', '),
                            Icons.auto_awesome,
                          ),
                          if (scan.personalityTraits.isNotEmpty)
                            _buildQuickMetric(
                              'Personality',
                              scan.personalityTraits.join(', '),
                              Icons.psychology,
                            ),
                          if (scan.futurePredictions.isNotEmpty)
                            _buildQuickMetric(
                              'Predictions',
                              scan.futurePredictions.join(', '),
                              Icons.visibility_outlined,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _confirmDelete(context, entry[DatabaseHelper.columnId] as int),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.delete_sweep_outlined,
                      color: _errorColor.withValues(alpha: 0.9),
                      size: 22,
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

  Widget _buildQuickMetric(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: _primaryColor.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: _primaryColor.withValues(alpha: 0.8),
          ),
          const SizedBox(width: 5),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 11,
              color: _accentColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showDetails(
      BuildContext context,
      Map<String, dynamic> entry,
      PalmScanResult scan,
      Uint8List? imageBytes,
      ) {
    final formattedReadingType = scan.readingType.isNotEmpty
        ? scan.readingType[0].toUpperCase() + scan.readingType.substring(1)
        : scan.readingType;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: _scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: _iconColorInactive.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              formattedReadingType,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _textColorPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close_rounded,
                              color: _textColorSecondary,
                              size: 26,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _primaryColor.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${(scan.confidence * 100).toStringAsFixed(0)}% confidence',
                                style: TextStyle(
                                  color: _primaryColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _accentColor.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                scan.dominantFeatures ?? 'General Reading',
                                style: TextStyle(
                                  color: _accentColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (imageBytes != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(
                            imageBytes,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        Container(
                          height: 220,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _iconColorInactive.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.park_outlined, // Custom palm icon
                              size: 60,
                              color: _iconColorInactive,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: _textColorSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            DateFormat('MMM d, yyyy  hh:mm a').format(
                              DateTime.fromMillisecondsSinceEpoch(
                                entry[DatabaseHelper.columnTimestamp] as int,
                              ),
                            ),
                            style: TextStyle(
                              color: _textColorSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        height: 36,
                        thickness: 1,
                        color: _iconColorInactive.withValues(alpha: 0.5),
                      ),
                      _buildSectionTitle('Reading Details', Icons.description_outlined),
                      Text(
                        scan.description,
                        style: TextStyle(
                          color: _textColorPrimary.withValues(alpha: 0.90),
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      Divider(
                        height: 36,
                        thickness: 1,
                        color: _iconColorInactive.withValues(alpha: 0.5),
                      ),
                      _buildSectionTitle('Main Features', Icons.auto_awesome),
                      ...scan.mainFeatures.map(
                            (feature) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 4, right: 10),
                                child: Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: _primaryColor,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  feature,
                                  style: TextStyle(
                                    color: _textColorPrimary.withValues(alpha: 0.90),
                                    fontSize: 15,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(
                        height: 36,
                        thickness: 1,
                        color: _iconColorInactive.withValues(alpha: 0.5),
                      ),
                      _buildSectionTitle('Personality Traits', Icons.psychology),
                      ...scan.personalityTraits.map(
                            (trait) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 4, right: 10),
                                child: Icon(
                                  Icons.psychology_outlined,
                                  size: 18,
                                  color: _primaryColor,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  trait,
                                  style: TextStyle(
                                    color: _textColorPrimary.withValues(alpha: 0.90),
                                    fontSize: 15,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(
                        height: 36,
                        thickness: 1,
                        color: _iconColorInactive.withValues(alpha: 0.5),
                      ),
                      _buildSectionTitle('Future Predictions', Icons.visibility_outlined),
                      ...scan.futurePredictions.map(
                            (prediction) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 4, right: 10),
                                child: Icon(
                                  Icons.visibility_outlined,
                                  size: 18,
                                  color: _primaryColor,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  prediction,
                                  style: TextStyle(
                                    color: _textColorPrimary.withValues(alpha: 0.90),
                                    fontSize: 15,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (scan.specialMarkings != null) ...[
                        Divider(
                          height: 36,
                          thickness: 1,
                          color: _iconColorInactive.withValues(alpha: 0.5),
                        ),
                        _buildSectionTitle('Special Markings', Icons.star_outline),
                        Text(
                          scan.specialMarkings!,
                          style: TextStyle(
                            color: _textColorPrimary.withValues(alpha: 0.90),
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ],
                      if (scan.handShape != null) ...[
                        Divider(
                          height: 36,
                          thickness: 1,
                          color: _iconColorInactive.withValues(alpha: 0.5),
                        ),
                        _buildSectionTitle('Hand Shape', Icons.handshake_outlined),
                        Text(
                          scan.handShape!,
                          style: TextStyle(
                            color: _textColorPrimary.withValues(alpha: 0.90),
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ],
                      if (scan.timeFrame != null) ...[
                        Divider(
                          height: 36,
                          thickness: 1,
                          color: _iconColorInactive.withValues(alpha: 0.5),
                        ),
                        _buildSectionTitle('Time Frame', Icons.access_time),
                        Text(
                          scan.timeFrame!,
                          style: TextStyle(
                            color: _textColorPrimary.withValues(alpha: 0.90),
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: _accentColor, size: 22),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: _textColorPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: _errorColor.withValues(alpha: 0.9),
              size: 26,
            ),
            const SizedBox(width: 10),
            const Text(
              'Confirm Deletion',
              style: TextStyle(
                color: _textColorPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to permanently delete this palm scan?',
          style: TextStyle(color: _textColorSecondary),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: _textColorSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final provider = Provider.of<PalmScanProvider>(context, listen: false);
              await provider.deleteScan(id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _errorColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAnalytics(BuildContext context) {
    final provider = Provider.of<PalmScanProvider>(context, listen: false);
    if (provider.scanHistory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No data available for analytics yet.'),
          backgroundColor: _textColorSecondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    final byType = provider.getReadingTypeCount();
    final byConfidence = provider.getAverageConfidenceByType();
    final overallAvgConfidence = provider.getOverallAverageConfidence();
    final featuresCount = provider.getMainFeaturesCount();

    String capitalizeWords(String input) {
      if (input.isEmpty) return input;
      return input
          .split(' ')
          .map((word) => word.isEmpty
          ? word
          : word[0].toUpperCase() + word.substring(1).toLowerCase())
          .join(' ');
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: _scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: _iconColorInactive.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildSectionTitle('Statistics', Icons.analytics_outlined),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Total Scans',
                              provider.scanHistory.length.toString(),
                              Icons.photo_camera_back_outlined,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildStatCard(
                              'Reading Types',
                              byType.length.toString(),
                              Icons.auto_awesome,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Avg Confidence',
                              '${(overallAvgConfidence * 100).toStringAsFixed(0)}%',
                              Icons.verified_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Divider(
                        height: 1,
                        color: _iconColorInactive.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 20),
                      if (byType.isNotEmpty) ...[
                        _buildSectionTitle('Reading Type Distribution', Icons.pie_chart_outline),
                        const SizedBox(height: 10),
                        ..._buildTypeDistributionItems(byType),
                        const SizedBox(height: 24),
                      ],
                      if (featuresCount.isNotEmpty) ...[
                        _buildSectionTitle('Main Features', Icons.auto_awesome),
                        const SizedBox(height: 10),
                        ...featuresCount.entries.map((e) {
                          final total = featuresCount.values.fold(0, (sum, item) => sum + item);
                          final percentage = total > 0 ? (e.value / total) : 0.0;
                          return _buildAnalyticsBar(
                            context,
                            capitalizeWords(e.key),
                            e.value,
                            percentage,
                            _typeColors[e.key.hashCode.abs() % _typeColors.length],
                          );
                        }),
                        const SizedBox(height: 24),
                      ],
                      if (byConfidence.isNotEmpty) ...[
                        _buildSectionTitle('Average Confidence by Type', Icons.verified_user),
                        const SizedBox(height: 10),
                        ...byConfidence.entries.map((e) {
                          return _buildAnalyticsBar(
                            context,
                            capitalizeWords(e.key),
                            (e.value * 100).toInt(),
                            e.value,
                            _typeColors[e.key.hashCode.abs() % _typeColors.length],
                            isPercentage: true,
                          );
                        }),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTypeDistributionItems(Map<String, int> byType) {
    const maxToShow = 5;
    final typeEntries = byType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = byType.values.fold(0, (sum, item) => sum + item);

    if (typeEntries.length > maxToShow) {
      final othersCount = typeEntries.sublist(maxToShow).fold(0, (sum, e) => sum + e.value);
      return [
        ...typeEntries.take(maxToShow).map(
              (e) => _buildTypeDistributionItem(e.key, e.value, total),
        ),
        _buildTypeDistributionItem('Others', othersCount, total),
      ];
    }
    return typeEntries
        .map((e) => _buildTypeDistributionItem(e.key, e.value, total))
        .toList();
  }

  Widget _buildTypeDistributionItem(String type, int count, int total) {
    final percentage = total > 0 ? (count / total) : 0.0;
    final colorIndex = type.hashCode.abs() % _typeColors.length;
    final color = _typeColors[colorIndex];

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
      title: Text(
        type,
        style: TextStyle(
          fontSize: 14,
          color: _textColorPrimary,
        ),
      ),
      trailing: Text(
        '$count (${(percentage * 100).toStringAsFixed(0)}%)',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: _textColorPrimary,
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: _shadowColor.withValues(alpha: 0.2),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: _primaryColor),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: _textColorSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textColorPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsBar(
      BuildContext context,
      String label,
      int count,
      double percentage,
      Color barColor, {
        bool isPercentage = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: _textColorSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  isPercentage
                      ? '${percentage.toStringAsFixed(1)}%'
                      : '$count (${(percentage * 100).toStringAsFixed(0)}%)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _textColorPrimary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: barColor.withValues(alpha: 0.4),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}