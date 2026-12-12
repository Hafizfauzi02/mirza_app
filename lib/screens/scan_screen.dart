import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/plant_scan.dart';
import '../services/chilli_classifier.dart';
import '../theme/app_theme.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    required this.onScanCompleted,
    this.pickImage,
    this.analyze,
  });

  final ValueChanged<PlantScan> onScanCompleted;
  final Future<XFile?> Function(ImageSource source)? pickImage;
  final Future<PlantScan> Function(Uint8List bytes)? analyze;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _isAnalyzing = false;

  Future<void> _selectImage(ImageSource source) async {
    if (_isAnalyzing) return;
    setState(() => _isAnalyzing = true);
    try {
      final file =
          await (widget.pickImage?.call(source) ??
              ImagePicker().pickImage(source: source));
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      await WidgetsBinding.instance.endOfFrame;
      final scan =
          await (widget.analyze?.call(bytes) ??
              ChilliClassifier().analyze(bytes));
      if (!mounted) return;
      widget.onScanCompleted(scan);
    } catch (error, stackTrace) {
      debugPrint('Leaf analysis failed: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not analyze the photo: $error')),
      );
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('NEW ANALYSIS', style: AppTypography.eyebrow),
            const SizedBox(height: 4),
            const Text('Scan a Plant', style: AppTypography.pageTitle),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF232B1B),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.7),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.eco_outlined,
                            size: 48,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _isAnalyzing
                                ? 'Analyzing leaf...'
                                : 'Photograph or select\na single chilli leaf',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: FilledButton.icon(
                        onPressed: _isAnalyzing
                            ? null
                            : () => _selectImage(ImageSource.camera),
                        icon: _isAnalyzing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.photo_camera_outlined),
                        label: Text(
                          _isAnalyzing ? 'Analyzing...' : 'Capture Leaf Photo',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isAnalyzing
                    ? null
                    : () => _selectImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Upload from Gallery'),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Use a chilli leaf photo in natural daylight. The model always '
                'predicts one of its known classes, even for unrelated photos.',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
