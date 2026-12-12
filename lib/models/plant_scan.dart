import 'package:flutter/material.dart';
import 'dart:typed_data';

enum ScanStatus { healthy, warning, critical }

enum PlantVisualStyle { monstera, pothos, fiddleLeaf, calathea, snakePlant }

class PlantScan {
  const PlantScan({
    required this.id,
    required this.plantName,
    required this.diagnosis,
    required this.dateLabel,
    required this.confidencePercent,
    required this.status,
    required this.visualStyle,
    required this.careAdvice,
    this.imageBytes,
  });

  final String id;
  final String plantName;
  final String diagnosis;
  final String dateLabel;
  final int confidencePercent;
  final ScanStatus status;
  final PlantVisualStyle visualStyle;
  final String careAdvice;
  final Uint8List? imageBytes;

  String get badgeLabel => status == ScanStatus.healthy ? 'Healthy' : 'Alert';
}

class GardenSummary {
  const GardenSummary({
    required this.plantsCount,
    required this.alertsCount,
    required this.scansCount,
  });

  final int plantsCount;
  final int alertsCount;
  final int scansCount;
}

const GardenSummary initialGardenSummary = GardenSummary(
  plantsCount: 12,
  alertsCount: 2,
  scansCount: 47,
);

const List<PlantScan> samplePlantScans = [
  PlantScan(
    id: 'scan-1',
    plantName: 'Monstera deliciosa',
    diagnosis: 'Healthy',
    dateLabel: 'Today, 9:14am',
    confidencePercent: 94,
    status: ScanStatus.healthy,
    visualStyle: PlantVisualStyle.monstera,
    careAdvice:
        'Leaves show vibrant coloration and strong turgor. Continue bright indirect light and water when the top 2 inches of soil feel dry.',
  ),
  PlantScan(
    id: 'scan-2',
    plantName: 'Pothos aureum',
    diagnosis: 'Root Rot (Early)',
    dateLabel: 'Jun 30, 2026',
    confidencePercent: 81,
    status: ScanStatus.warning,
    visualStyle: PlantVisualStyle.pothos,
    careAdvice:
        'Early moisture stress detected near lower stems. Allow soil to dry thoroughly, inspect drainage holes, and trim any soft brown roots.',
  ),
  PlantScan(
    id: 'scan-3',
    plantName: 'Fiddle Leaf Fig',
    diagnosis: 'Bacterial Leaf Spot',
    dateLabel: 'Jun 27, 2026',
    confidencePercent: 88,
    status: ScanStatus.critical,
    visualStyle: PlantVisualStyle.fiddleLeaf,
    careAdvice:
        'Dark lesions with light halos indicate bacterial spotting. Isolate from nearby plants, avoid misting foliage, and prune affected leaves.',
  ),
  PlantScan(
    id: 'scan-4',
    plantName: 'Calathea orbifolia',
    diagnosis: 'Healthy',
    dateLabel: 'Jun 22, 2026',
    confidencePercent: 96,
    status: ScanStatus.healthy,
    visualStyle: PlantVisualStyle.calathea,
    careAdvice:
        'Foliage pattern and humidity response look great. Keep using filtered water and maintain moderate humidity.',
  ),
  PlantScan(
    id: 'scan-5',
    plantName: 'Sansevieria trifasciata',
    diagnosis: 'Healthy',
    dateLabel: 'Jun 18, 2026',
    confidencePercent: 92,
    status: ScanStatus.healthy,
    visualStyle: PlantVisualStyle.snakePlant,
    careAdvice:
        'Upright leaf structure with no signs of overwatering. Water sparingly every 2–3 weeks.',
  ),
];

/// Returns the greeting label based on the local time of day.
String greetingForHour(int hour) {
  if (hour < 12) return 'GOOD MORNING';
  if (hour < 17) return 'GOOD AFTERNOON';
  return 'GOOD EVENING';
}

Color badgeBackgroundColor(ScanStatus status) {
  switch (status) {
    case ScanStatus.healthy:
      return const Color(0xFFE4EDDD);
    case ScanStatus.warning:
      return const Color(0xFFF4ECD4);
    case ScanStatus.critical:
      return const Color(0xFFF4DFDA);
  }
}

Color badgeForegroundColor(ScanStatus status) {
  switch (status) {
    case ScanStatus.healthy:
      return const Color(0xFF4D732E);
    case ScanStatus.warning:
      return const Color(0xFF946E1E);
    case ScanStatus.critical:
      return const Color(0xFFA3483B);
  }
}
