import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

import '../models/plant_scan.dart';

class ChilliClassifier {
  Future<PlantScan> analyze(Uint8List bytes) async {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException(
        'The selected file is not a supported image.',
      );
    }
    final image = img.copyResize(
      img.bakeOrientation(decoded),
      width: 224,
      height: 224,
      interpolation: img.Interpolation.linear,
    );
    final input = Float32List(224 * 224 * 3);
    var offset = 0;
    for (final pixel in image) {
      input[offset++] = pixel.r.toDouble();
      input[offset++] = pixel.g.toDouble();
      input[offset++] = pixel.b.toDouble();
    }

    final labels = (await rootBundle.loadString('assets/models/labels.txt'))
        .split(RegExp(r'\r?\n'))
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList();
    if (kIsWeb) await initializeWeb();
    final interpreter = await Interpreter.fromAsset(
      'assets/models/chilli_model.tflite',
    );
    try {
      final inputs = interpreter.getInputTensors();
      final outputs = interpreter.getOutputTensors();
      if (inputs.length != 1 ||
          outputs.length != 1 ||
          inputs.first.type != TensorType.float32 ||
          !listEquals(inputs.first.shape, [1, 224, 224, 3]) ||
          outputs.first.type != TensorType.float32 ||
          !listEquals(outputs.first.shape, [1, labels.length]) ||
          labels.isEmpty) {
        throw StateError(
          'The model input, output, or labels are incompatible.',
        );
      }

      final output = [List<double>.filled(labels.length, 0)];
      interpreter.run(input.buffer.asUint8List(), output);
      return scanFromScores(labels, output.single, bytes);
    } finally {
      interpreter.close();
    }
  }
}

@visibleForTesting
PlantScan scanFromScores(
  List<String> labels,
  List<double> scores,
  Uint8List bytes,
) {
  if (labels.isEmpty ||
      labels.length != scores.length ||
      scores.any((score) => !score.isFinite || score < 0 || score > 1)) {
    throw StateError('The model returned invalid classification scores.');
  }
  var best = 0;
  for (var i = 1; i < scores.length; i++) {
    if (scores[i] > scores[best]) best = i;
  }
  final label = labels[best];
  final diagnosis = label
      .split('_')
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
  final healthy = label.toLowerCase() == 'healthy';
  return PlantScan(
    id: 'scan-${DateTime.now().microsecondsSinceEpoch}',
    plantName: 'Chilli',
    diagnosis: diagnosis,
    dateLabel: 'Just now',
    confidencePercent: (scores[best] * 100).round(),
    status: healthy ? ScanStatus.healthy : ScanStatus.warning,
    visualStyle: PlantVisualStyle.calathea,
    imageBytes: bytes,
    careAdvice: _careAdviceFor(label),
  );
}

String _careAdviceFor(String label) {
  final advice = switch (label.toLowerCase()) {
    'bacterial_spot' =>
      'Remove badly affected leaves and dispose of them away from the garden. '
          'Water at the soil level, avoid handling wet plants, and clean tools '
          'between plants. Check nearby plants for spots.',
    'cercospora' =>
      'Remove badly affected leaves and fallen debris. Water at the soil level '
          'and improve spacing and airflow around the plant. Monitor other '
          'leaves for spreading spots.',
    'curl_virus' =>
      'Keep the affected plant away from healthy plants where practical. '
          'Inspect leaf undersides for whiteflies and other insects, and consult '
          'a local agricultural expert about identification and control. '
          'Viral infections cannot be cured; confirm the cause before removing '
          'the plant.',
    'healthy' =>
      'Continue providing sunlight, well-drained soil, and regular watering. '
          'Check the soil before watering and monitor leaves for new changes.',
    'nutrient_deficiency' =>
      'Check watering and drainage first. Consider a soil test or local '
          'agricultural advice before adding fertilizer; similar symptoms can '
          'have different causes. Avoid excessive fertilizer.',
    'powdery_mildew' =>
      'Remove badly affected leaves and improve spacing and airflow. Water at '
          'the soil level and monitor nearby plants. If symptoms spread, ask '
          'a local agricultural expert about suitable treatment.',
    _ =>
      'No specific care guidance is available for this predicted condition. '
          'Inspect the plant and consult a local agricultural expert.',
  };
  return '$advice\n\n'
      'This is a model prediction, not a confirmed diagnosis. '
      'Consult a local agricultural expert if concerned.';
}
