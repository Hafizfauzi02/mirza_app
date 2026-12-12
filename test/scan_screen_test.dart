import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mirza_app/models/plant_scan.dart';
import 'package:mirza_app/screens/scan_screen.dart';
import 'package:mirza_app/services/chilli_classifier.dart';

void main() {
  for (final source in ImageSource.values) {
    testWidgets('${source.name} photo uses the classifier', (tester) async {
      ImageSource? selected;
      Uint8List? analyzed;
      PlantScan? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScanScreen(
              pickImage: (value) async {
                selected = value;
                return XFile.fromData(Uint8List.fromList([1, 2]));
              },
              analyze: (bytes) async {
                analyzed = bytes;
                return scanFromScores(['healthy'], [0.9], bytes);
              },
              onScanCompleted: (scan) => result = scan,
            ),
          ),
        ),
      );
      await tester.tap(
        find.text(
          source == ImageSource.camera
              ? 'Capture Leaf Photo'
              : 'Upload from Gallery',
        ),
      );
      await tester.pumpAndSettle();
      expect(selected, source);
      expect(analyzed, [1, 2]);
      expect(result?.diagnosis, 'Healthy');
    });
  }

  testWidgets('cancel and errors do not create a scan', (tester) async {
    var fail = false;
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanScreen(
            pickImage: (_) async {
              if (fail) throw StateError('Picker failed');
              return null;
            },
            onScanCompleted: (_) => completed = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Upload from Gallery'));
    await tester.pumpAndSettle();
    expect(completed, isFalse);
    fail = true;
    await tester.tap(find.text('Upload from Gallery'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not analyze the photo'), findsOneWidget);
    expect(completed, isFalse);
  });
}
