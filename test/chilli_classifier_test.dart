import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mirza_app/models/plant_scan.dart';
import 'package:mirza_app/services/chilli_classifier.dart';

void main() {
  test('maps the highest model score to the corresponding label', () {
    final image = Uint8List.fromList([1, 2]);
    final scan = scanFromScores(
      ['healthy', 'bacterial_spot', 'curl_virus'],
      [0.1, 0.8, 0.1],
      image,
    );
    expect(scan.diagnosis, 'Bacterial Spot');
    expect(scan.confidencePercent, 80);
    expect(scan.status, ScanStatus.warning);
    expect(scan.imageBytes, same(image));
  });

  test('maps healthy and rejects invalid model output', () {
    final image = Uint8List(0);
    expect(
      scanFromScores(['healthy'], [0.9], image).status,
      ScanStatus.healthy,
    );
    expect(() => scanFromScores(['healthy'], [], image), throwsStateError);
    expect(
      () => scanFromScores(['healthy'], [double.nan], image),
      throwsStateError,
    );
  });

  test(
    'selects condition-specific offline advice and retains the disclaimer',
    () {
      final cases = {
        'bacterial_spot': 'avoid handling wet plants',
        'cercospora': 'fallen debris',
        'curl_virus': 'Viral infections cannot be cured',
        'healthy': 'well-drained soil',
        'nutrient_deficiency': 'soil test',
        'powdery_mildew': 'spacing and airflow',
        'unknown_condition': 'No specific care guidance',
      };
      for (final entry in cases.entries) {
        final scan = scanFromScores([entry.key], [0.8], Uint8List(0));
        expect(scan.careAdvice, contains(entry.value), reason: entry.key);
        expect(scan.careAdvice, contains('not a confirmed diagnosis'));
      }
    },
  );
}
