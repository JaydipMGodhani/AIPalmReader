// screens/scanner_screen.dart
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:palmreaderapp/models/model.dart';
import 'package:palmreaderapp/provider/provider.dart';
import 'package:provider/provider.dart';

class PalmScannerScreen extends StatefulWidget {
  final Uint8List? initialImageBytes;
  const PalmScannerScreen({super.key, this.initialImageBytes});

  static const Color _scaffoldBackgroundColor = Color(0xFFF5F7FA);
  static const Color _appBarTitleColor = Color(0xFF6A1B9A);
  static const Color _appBarIconColor = Color(0xFF9C27B0);

  @override
  State<PalmScannerScreen> createState() => _PalmScannerScreenState();
}

class _PalmScannerScreenState extends State<PalmScannerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PalmScannerScreen._scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        title: const Text(
          'AI Palm Reader',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: PalmScannerScreen._appBarTitleColor,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.history_outlined,
              color: PalmScannerScreen._appBarIconColor,
            ),
            onPressed: () => Navigator.pushNamed(context, '/palm_scan_history'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 14.0, vertical: 5.0),
        child: PalmScannerModule(initialImageBytes: widget.initialImageBytes),
      ),
    );
  }
}

class PalmScannerModule extends StatefulWidget {
  final Uint8List? initialImageBytes;
  const PalmScannerModule({super.key, this.initialImageBytes});

  @override
  State<PalmScannerModule> createState() => _PalmScannerModuleState();
}

class _PalmScannerModuleState extends State<PalmScannerModule> {
  static const Color _primaryColor = Color(0xFF9C27B0);
  static const Color _lightPrimaryColor = Color(0xFFE1BEE7);
  static const Color _accentColor = Color(0xFF6A1B9A);
  static const Color _cardBackgroundColor = Colors.white;
  static const Color _textColorPrimary = Color(0xFF333333);
  static const Color _textColorSecondary = Color(0xFF666666);
  static const Color _iconColorActive = _primaryColor;
  static const Color _iconColorInactive = Colors.grey;
  static const Color _errorColor = Color(0xFFD32F2F);
  static const Color _errorBackgroundColor = Color(0xFFFFEBEE);

  // final String apiKey = ApiConfig.geminiApiKey;
  final String apiKey = 'AIzaSyBb3zlhns69XVf0rIkRV1_nbwSU-C4WiEk';
  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedImageBytes;
  bool _isProcessing = false;
  String? _errorMessage;
  PalmScanResult? _scanResult;

  @override
  void initState() {
    final provider = Provider.of<PalmScanProvider>(context, listen: false);
    if (provider.scanHistory.isEmpty) {
      if (widget.initialImageBytes != null) {
        _selectedImageBytes = widget.initialImageBytes;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _analyzePalm();
        });
      }
    }else{
      _selectedImageBytes = null;
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Palm Reading Scanner',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: _textColorPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: 1.1,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withAlpha((0.2 * 255).toInt()),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _selectedImageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.memory(
                      _selectedImageBytes!,
                      fit: BoxFit.cover,
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.park_outlined, // Closest default outline icon
                          size: 70,
                          color: _iconColorInactive,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Take or select a photo of a palm',
                          style: TextStyle(
                            color: _textColorSecondary.withAlpha(
                              (0.9 * 255).toInt(),
                            ),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.photo_library_outlined, size: 20),
                label: const Text('Gallery'),
                onPressed: _pickImageFromGallery,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _lightPrimaryColor,
                  foregroundColor: _accentColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 1,
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt_outlined, size: 20),
                label: const Text('Camera'),
                onPressed: _takePhoto,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _lightPrimaryColor,
                  foregroundColor: _accentColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 1,
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _selectedImageBytes != null && !_isProcessing
              ? _analyzePalm
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            minimumSize: const Size(double.infinity, 52),
            elevation: 3,
            disabledBackgroundColor: _primaryColor.withAlpha(
              (0.7 * 255).toInt(),
            ),
          ),
          child: _isProcessing
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
              : const Text('Analyze Palm'),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _errorBackgroundColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _errorColor.withAlpha((0.7 * 255).toInt()),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: _errorColor, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: _errorColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (_scanResult != null)
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: _buildResultsCard(),
          ),
        SizedBox(height: 120),
      ],
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
    FontWeight? valueWeight,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _iconColorActive, size: 22),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: _textColorPrimary,
              fontSize: 16,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: valueColor ?? _textColorSecondary,
                fontWeight: valueWeight ?? FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCard() {
    return Card(
      elevation: 3.0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      color: _cardBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Palm Reading Analysis',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _accentColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  _buildInfoRow(
                    Icons.psychology_outlined,
                    'Reading Type',
                    _scanResult!.readingType,
                    valueWeight: FontWeight.w600,
                  ),
                  _buildInfoRow(
                    Icons.verified_outlined,
                    'Confidence',
                    '${(_scanResult!.confidence * 100).toStringAsFixed(0)}%',
                    valueWeight: FontWeight.w500,
                  ),
                  _buildInfoRow(
                    Icons.handshake_outlined,
                    'Hand Shape',
                    _scanResult!.handShape ?? 'Not specified',
                  ),
                  Divider(
                    height: 22,
                    thickness: 0.8,
                    color: Colors.grey.shade200,
                  ),
                  Text(
                    'Reading Details:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: _textColorPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return GridView(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 250, // max width per card
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.9, // more vertical space
                            ),
                        children: [
                          if (_scanResult?.dominantFeatures != null)
                            _buildMetricCard(
                              'Dominant Features',
                              _scanResult!.dominantFeatures!,
                              Icons.star_outline,
                            ),
                          if (_scanResult?.specialMarkings != null)
                            _buildMetricCard(
                              'Special Markings',
                              _scanResult!.specialMarkings!,
                              Icons.auto_awesome_mosaic_outlined,
                            ),
                          if (_scanResult?.readingIntensity != null)
                            _buildMetricCard(
                              'Reading Intensity',
                              _scanResult!.readingIntensity!,
                              Icons.speed_outlined,
                            ),
                          if (_scanResult?.timeFrame != null)
                            _buildMetricCard(
                              'Time Frame',
                              _scanResult!.timeFrame!,
                              Icons.access_time_outlined,
                            ),
                        ],
                      );
                    },
                  ),
                  const Divider(height: 17, thickness: 0.8, color: Colors.grey),
                  Text(
                    'Description:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: _textColorPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _scanResult!.description,
                    style: TextStyle(
                      color: _textColorSecondary,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Main Features:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: _textColorPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _scanResult!.mainFeatures
                        .map(
                          (feature) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  color: _primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    feature,
                                    style: TextStyle(
                                      color: _textColorSecondary,
                                      fontSize: 15,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Personality Traits:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: _textColorPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _scanResult!.personalityTraits
                        .map(
                          (trait) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.face_outlined,
                                  color: _primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    trait,
                                    style: TextStyle(
                                      color: _textColorSecondary,
                                      fontSize: 15,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Future Predictions:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: _textColorPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _scanResult!.futurePredictions
                        .map(
                          (prediction) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.visibility_outlined,
                                  color: _primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    prediction,
                                    style: TextStyle(
                                      color: _textColorSecondary,
                                      fontSize: 15,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData iconData) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: _lightPrimaryColor.withAlpha((0.28 * 255).toInt()),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _lightPrimaryColor.withAlpha((0.7 * 255).toInt()),
          width: 1,
        ),
      ),
      child: IntrinsicHeight(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(iconData, size: 17, color: _primaryColor),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      color: _accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _textColorPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );
      if (pickedFile != null) {
        final bytes = await File(pickedFile.path).readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _scanResult = null;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to pick image: ${e.toString()}';
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
      );
      if (pickedFile != null) {
        final bytes = await File(pickedFile.path).readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _scanResult = null;
          _errorMessage = null;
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

  Future<void> _analyzePalm() async {
    if (_selectedImageBytes == null) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
      _scanResult = null;
    });

    int retryCount = 0;
    const maxRetries = 2;
    bool success = false;

    while (retryCount < maxRetries && !success) {
      try {
        final String base64Image = base64Encode(_selectedImageBytes!);

        final response = await http
            .post(
              Uri.parse(
                'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
              ),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {
                        'text':
                            'Analyze this image of a palm and provide a palm reading:\n'
                            'Your response MUST be valid JSON following EXACTLY this format:\n'
                            '{\n'
                            '  "reading_type": "string",\n'
                            '  "confidence": number,\n'
                            '  "description": "string",\n'
                            '  "main_features": ["string"],\n'
                            '  "personality_traits": ["string"],\n'
                            '  "future_predictions": ["string"],\n'
                            '  "dominant_features": "string",\n'
                            '  "special_markings": "string",\n'
                            '  "hand_shape": "string",\n'
                            '  "intensity": "string",\n'
                            '  "time_frame": "string"\n'
                            '}\n'
                            'Do NOT include any additional text or markdown formatting outside the JSON object.',
                      },
                      {
                        'inlineData': {
                          'mimeType': 'image/jpeg',
                          'data': base64Image,
                        },
                      },
                    ],
                  },
                ],
                'generationConfig': {'response_mime_type': 'application/json'},
              }),
            )
            .timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);

          if (jsonResponse['candidates'] == null ||
              jsonResponse['candidates'].isEmpty ||
              jsonResponse['candidates'][0]['content'] == null ||
              jsonResponse['candidates'][0]['content']['parts'] == null ||
              jsonResponse['candidates'][0]['content']['parts'].isEmpty) {
            throw Exception(
              'Invalid API response structure: Missing candidates or content parts.',
            );
          }

          String content =
              jsonResponse['candidates'][0]['content']['parts'][0]['text'];
          content = _sanitizeApiResponse(content);

          final resultJson = jsonDecode(content);
          _validateResponse(resultJson);

          if (mounted) {
            setState(() {
              _scanResult = PalmScanResult.fromJson(resultJson);
            });
          }

          if (mounted) {
            final provider = Provider.of<PalmScanProvider>(
              context,
              listen: false,
            );
            await provider.saveScan(
              _scanResult!.readingType,
              _selectedImageBytes!,
              content,
              readingType: _scanResult!.readingType,
              confidence: _scanResult!.confidence,
              mainFeatures: _scanResult!.mainFeatures.join(', '),
            );
          }

          success = true;
        } else {
          String apiErrorMessage = 'API Error: ${response.statusCode}';
          try {
            final errorJson = jsonDecode(response.body);
            if (errorJson['error'] != null &&
                errorJson['error']['message'] != null) {
              apiErrorMessage = 'API Error: ${errorJson['error']['message']}';
            }
          } catch (_) {}
          throw Exception(apiErrorMessage);
        }
      } on FormatException {
        if (retryCount >= maxRetries - 1) {
          if (mounted) {
            setState(() {
              _errorMessage =
                  'Failed to parse API response. Please try again with a different image.';
            });
          }
        }
        await Future.delayed(const Duration(seconds: 1));
      } on TimeoutException {
        if (retryCount >= maxRetries - 1) {
          if (mounted) {
            setState(() {
              _errorMessage =
                  'Request timed out. Please check your internet connection.';
            });
          }
        }
        await Future.delayed(const Duration(seconds: 1));
      } catch (e) {
        if (retryCount >= maxRetries - 1) {
          if (mounted) {
            setState(() {
              _errorMessage = 'An error occurred: ${e.toString()}';
            });
          }
        }
        await Future.delayed(const Duration(seconds: 1));
      } finally {
        retryCount++;
      }
    }

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  String _sanitizeApiResponse(String content) {
    if (content.startsWith('```') && content.endsWith('```')) {
      content = content.substring(3, content.length - 3).trim();
      if (content.startsWith('json')) {
        content = content.substring(4).trim();
      }
    }

    final jsonStart = content.indexOf('{');
    final jsonEnd = content.lastIndexOf('}');
    if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
      content = content.substring(jsonStart, jsonEnd + 1);
    }

    return content;
  }

  void _validateResponse(Map<String, dynamic> resultJson) {
    final requiredFields = ['reading_type', 'confidence', 'description'];

    for (final field in requiredFields) {
      if (resultJson[field] == null) {
        throw Exception('Missing required field: $field');
      }
    }

    final rawConfidence = resultJson['confidence'];
    if (rawConfidence is! num && rawConfidence is! String) {
      throw Exception('Invalid confidence type. Expected number or string.');
    }

    final normalizedConfidence = PalmScanResult.normalizeConfidence(
      rawConfidence,
    );
    if (normalizedConfidence < 0.0 || normalizedConfidence > 1.0) {
      throw Exception('Confidence value out of range: $normalizedConfidence');
    }
  }
}
