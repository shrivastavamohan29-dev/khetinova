import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/agrinova_button.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';
import 'analysis_result_screen.dart';

class CropScannerScreen extends StatefulWidget {
  const CropScannerScreen({super.key});

  @override
  State<CropScannerScreen> createState() => _CropScannerScreenState();
}

class _CropScannerScreenState extends State<CropScannerScreen> {
  final ImagePicker _picker = ImagePicker();

  Uint8List? _imageBytes;
  String? _imageName;
  bool _isLoading = false;
  String _statusText = 'Analyzing crop image...';
  int _statusStep = 0;

  Future<void> _pickImageFrom(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 88,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _imageName = image.name;
      });
    } catch (_) {
      _showMessage('Unable to access the selected image. Check permissions.');
    }
  }

  Future<void> _takePhoto() async => _pickImageFrom(ImageSource.camera);
  Future<void> _pickFromGallery() async => _pickImageFrom(ImageSource.gallery);

  void _removeImage() => setState(() {
        _imageBytes = null;
        _imageName = null;
        _statusText = 'Analyzing crop image...';
        _statusStep = 0;
      });

  Future<void> _analyzeCrop() async {
    if (_imageBytes == null) {
      _showMessage('Please select a crop image first.');
      return;
    }

    setState(() {
      _isLoading = true;
      _statusStep = 0;
    });

    final stages = [
      'Analyzing crop image...',
      'Checking crop health patterns...',
      'Identifying possible issues...',
      'Preparing your report...',
    ];

    for (var i = 0; i < stages.length; i++) {
      if (!mounted) return;
      setState(() {
        _statusText = stages[i];
        _statusStep = i + 1;
      });
      await Future.delayed(const Duration(milliseconds: 750));
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnalysisResultScreen(imageBytes: _imageBytes),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _imageBytes != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI Crop Doctor'),
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Hero intro card ──────────────────────────────────────
                  AppFeatureCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          height: 52,
                          width: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.eco_rounded,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Detect crop problems early',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Wheat, Rice, Tomato, Maize, Cotton & 50+ more',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // ── Image area ───────────────────────────────────────────
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Crop image',
                                style: AppTextStyles.headingSm),
                            const Spacer(),
                            if (hasImage)
                              GestureDetector(
                                onTap: _removeImage,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.errorBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                        color: AppColors.errorBorder),
                                  ),
                                  child: const Text(
                                    'Remove',
                                    style: TextStyle(
                                        color: AppColors.errorText,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Image preview / empty state
                        GestureDetector(
                          onTap: hasImage ? null : _pickFromGallery,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: double.infinity,
                            height: isWide ? 400 : 260,
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: hasImage
                                    ? AppColors.primaryGreen
                                    : AppColors.border,
                                width: hasImage ? 2 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: hasImage
                                ? Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(
                                        _imageBytes!,
                                        fit: BoxFit.cover,
                                      ),
                                      // Loading overlay
                                      if (_isLoading)
                                        Container(
                                          color: Colors.black
                                              .withValues(alpha: 0.55),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const SizedBox(
                                                width: 44,
                                                height: 44,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 3,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                              Text(
                                                _statusText,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              SizedBox(
                                                width: 180,
                                                child:
                                                    LinearProgressIndicator(
                                                  value: _statusStep / 4,
                                                  backgroundColor: Colors
                                                      .white
                                                      .withValues(alpha: 0.3),
                                                  valueColor:
                                                      const AlwaysStoppedAnimation(
                                                          Colors.white),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      // Image name label
                                      if (!_isLoading)
                                        Positioned(
                                          left: 12,
                                          bottom: 12,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Colors.black
                                                  .withValues(alpha: 0.55),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                    Icons.check_circle_rounded,
                                                    color: Color(0xFF4ADE80),
                                                    size: 14),
                                                const SizedBox(width: 5),
                                                Text(
                                                  _imageName ??
                                                      'Image selected',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        height: 80,
                                        width: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(24),
                                          boxShadow: [
                                            AppColors.shadowMd,
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_rounded,
                                          size: 38,
                                          color: AppColors.primaryGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Tap to upload a crop photo',
                                        style: AppTextStyles.headingSm,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Or use the buttons below',
                                        style: AppTextStyles.bodySm,
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Action buttons
                        Row(
                          children: [
                            Expanded(
                              child: SecondaryButton(
                                label: 'Camera',
                                icon: Icons.camera_alt_rounded,
                                height: 46,
                                onPressed: _isLoading ? null : _takePhoto,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SecondaryButton(
                                label: 'Gallery',
                                icon: Icons.photo_library_rounded,
                                height: 46,
                                onPressed:
                                    _isLoading ? null : _pickFromGallery,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        PrimaryButton(
                          label: _isLoading ? _statusText : 'Analyze Crop',
                          icon: _isLoading
                              ? null
                              : Icons.auto_awesome_rounded,
                          isLoading: _isLoading,
                          onPressed: _isLoading ? null : _analyzeCrop,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // ── Tip ─────────────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warningBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.warningBorder),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline_rounded,
                            color: AppColors.warningIcon, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'For best results: use clear daylight, keep the affected area in focus, and avoid shadows on the leaf.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.warningText,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // ── Supported crops ──────────────────────────────────────
                  const SectionHeader(
                    title: 'Supported Crops',
                    subtitle: 'Works best with these crop types',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      '🌾 Wheat',
                      '🌾 Rice',
                      '🌽 Maize',
                      '🍅 Tomato',
                      '🥔 Potato',
                      '🌿 Cotton',
                      '🫑 Soybean',
                      '🧅 Onion',
                      '🌱 Mustard',
                      '🥬 Vegetables',
                    ].map((crop) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            crop,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        )).toList(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}