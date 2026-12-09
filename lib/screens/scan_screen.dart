import 'package:flutter/material.dart';
import '../models/plant_scan.dart';
import '../theme/app_theme.dart';

/// Frontend Scan screen with a viewfinder frame and simulated leaf capture.
class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    required this.onScanCompleted,
  });

  final ValueChanged<PlantScan> onScanCompleted;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _isAnalyzing = false;

  void _simulateCapture() {
    if (_isAnalyzing) return;
    setState(() => _isAnalyzing = true);

    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final PlantScan newScan = PlantScan(
        id: 'scan-${DateTime.now().millisecondsSinceEpoch}',
        plantName: 'Peace Lily',
        diagnosis: 'Healthy',
        dateLabel: 'Just now',
        confidencePercent: 95,
        status: ScanStatus.healthy,
        visualStyle: PlantVisualStyle.calathea,
        careAdvice:
            'Leaves appear firm and evenly colored. Keep in medium indirect light and water when leaves slightly droop.',
      );
      setState(() => _isAnalyzing = false);
      widget.onScanCompleted(newScan);
    });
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
                                : 'Center a single leaf\ninside the frame',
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
                        onPressed: _isAnalyzing ? null : _simulateCapture,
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Tip: Use natural daylight and keep both healthy and spotted areas visible for higher accuracy.',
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
