import 'package:flutter/material.dart';
import '../models/plant_scan.dart';
import '../theme/app_theme.dart';
import '../widgets/plant_thumbnail.dart';

/// Displays detailed diagnosis and care guidance for a selected scan.
Future<void> showScanDetailSheet(BuildContext context, PlantScan scan) {
  final Color badgeBg = badgeBackgroundColor(scan.status);
  final Color badgeText = badgeForegroundColor(scan.status);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (context) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      PlantThumbnail(
                        style: scan.visualStyle,
                        size: 64,
                        imageBytes: scan.imageBytes,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              scan.plantName,
                              style: AppTypography.plantName,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              scan.diagnosis,
                              style: AppTypography.diagnosisItalic,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              scan.dateLabel,
                              style: AppTypography.timestamp,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              scan.badgeLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: badgeText,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${scan.confidencePercent}% model score',
                            style: AppTypography.timestamp,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 16),
                  const Text(
                    'CARE RECOMMENDATION',
                    style: AppTypography.eyebrow,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    scan.careAdvice,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
