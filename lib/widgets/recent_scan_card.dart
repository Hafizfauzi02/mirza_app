import 'package:flutter/material.dart';
import '../models/plant_scan.dart';
import '../theme/app_theme.dart';
import 'plant_thumbnail.dart';

/// Card representing a single plant scan entry in Recent Scans or History.
class RecentScanCard extends StatelessWidget {
  const RecentScanCard({super.key, required this.scan, required this.onTap});

  final PlantScan scan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color badgeBg = badgeBackgroundColor(scan.status);
    final Color badgeText = badgeForegroundColor(scan.status);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              PlantThumbnail(
                style: scan.visualStyle,
                size: 54,
                imageBytes: scan.imageBytes,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scan.plantName,
                      style: AppTypography.plantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      scan.diagnosis,
                      style: AppTypography.diagnosisItalic,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(scan.dateLabel, style: AppTypography.timestamp),
                  ],
                ),
              ),
              const SizedBox(width: 12),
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
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: badgeText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${scan.confidencePercent}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
