import 'package:flutter/material.dart';
import '../models/plant_scan.dart';
import '../theme/app_theme.dart';
import '../widgets/recent_scan_card.dart';
import '../widgets/scan_plant_banner.dart';
import '../widgets/stat_card.dart';
import 'scan_detail_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.summary,
    required this.recentScans,
    required this.onScanPressed,
    required this.onSeeAllPressed,
    this.greetingOverride,
  });

  final GardenSummary summary;
  final List<PlantScan> recentScans;
  final VoidCallback onScanPressed;
  final VoidCallback onSeeAllPressed;
  final String? greetingOverride;

  @override
  Widget build(BuildContext context) {
    final String greeting =
        greetingOverride ?? greetingForHour(DateTime.now().hour);
    final List<PlantScan> displayedScans = recentScans.take(3).toList();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(greeting, style: AppTypography.eyebrow),
            const SizedBox(height: 4),
            const Text('Your Garden', style: AppTypography.pageTitle),
            const SizedBox(height: 20),
            Row(
              children: [
                StatCard(
                  icon: Icons.check_circle_outline,
                  iconColor: AppColors.accentGreen,
                  value: '${summary.plantsCount}',
                  label: 'PLANTS',
                  onTap: onSeeAllPressed,
                ),
                const SizedBox(width: 12),
                StatCard(
                  icon: Icons.warning_amber_rounded,
                  iconColor: AppColors.warningText,
                  value: '${summary.alertsCount}',
                  label: 'ALERTS',
                  onTap: onSeeAllPressed,
                ),
                const SizedBox(width: 12),
                StatCard(
                  icon: Icons.trending_up_rounded,
                  iconColor: AppColors.textPrimary,
                  value: '${summary.scansCount}',
                  label: 'SCANS',
                  onTap: onSeeAllPressed,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ScanPlantBanner(onTap: onScanPressed),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('RECENT SCANS', style: AppTypography.eyebrow),
                GestureDetector(
                  onTap: onSeeAllPressed,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'See all',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.accentGreen,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: AppColors.accentGreen,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < displayedScans.length; i++) ...[
              RecentScanCard(
                scan: displayedScans[i],
                onTap: () => showScanDetailSheet(context, displayedScans[i]),
              ),
              if (i < displayedScans.length - 1) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
