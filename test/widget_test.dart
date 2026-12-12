import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mirza_app/main.dart';
import 'package:mirza_app/models/plant_scan.dart';
import 'package:mirza_app/screens/scan_detail_sheet.dart';
import 'package:mirza_app/services/chilli_classifier.dart';

void main() {
  testWidgets('Renders Your Garden dashboard and navigates tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MyApp(greetingOverride: 'GOOD MORNING', skipAuth: true),
    );

    expect(find.text('GOOD MORNING'), findsOneWidget);
    expect(find.text('Your Garden'), findsOneWidget);

    // Summary stats
    expect(find.text('12'), findsOneWidget);
    expect(find.text('PLANTS'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('ALERTS'), findsOneWidget);
    expect(find.text('47'), findsOneWidget);
    expect(find.text('SCANS'), findsOneWidget);

    // CTA banner & recent scans
    expect(find.text('Scan a plant'), findsOneWidget);
    expect(find.text('Monstera deliciosa'), findsOneWidget);
    expect(find.text('Pothos aureum'), findsOneWidget);
    expect(find.text('Fiddle Leaf Fig'), findsOneWidget);

    // Open scan detail sheet
    await tester.tap(find.text('Monstera deliciosa'));
    await tester.pumpAndSettle();
    expect(find.text('CARE RECOMMENDATION'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Navigate to History via See all
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.text('Scan History'), findsOneWidget);

    // Navigate to Scan tab
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Scan a Plant'), findsOneWidget);
  });

  testWidgets('long care advice is readable on a small screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final advice = scanFromScores(
      ['curl_virus'],
      [0.8],
      Uint8List(0),
    ).careAdvice;
    final scan = PlantScan(
      id: 'test',
      plantName: 'Chilli',
      diagnosis: 'Curl Virus',
      dateLabel: 'Just now',
      confidencePercent: 80,
      status: ScanStatus.warning,
      visualStyle: PlantVisualStyle.calathea,
      careAdvice: advice,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showScanDetailSheet(context, scan),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Viral infections cannot be cured'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Close'));
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
