class YoloPrediction {
  final String? label;
  final double confidencePercent;

  const YoloPrediction({
    required this.label,
    required this.confidencePercent,
  });
}

class YoloOutputParser {
  static const double minimumConfidence = 0.25;

  final List<String> labels;

  const YoloOutputParser({required this.labels});

  YoloPrediction parse(dynamic output, List<int> shape) {
    if (labels.isEmpty) {
      throw StateError('Daftar label model kosong.');
    }

    int bestClassIndex = 0;
    double bestScore = 0.0;

    if (shape.length == 3 && shape[0] == 1) {
      final batch = output[0] as List;
      final channelFirst =
          shape[1] == labels.length + 4 || shape[1] == labels.length + 5;
      final channelLast =
          shape[2] == labels.length + 4 || shape[2] == labels.length + 5;

      if (channelFirst == channelLast) {
        throw StateError(
          'Bentuk output model tidak cocok dengan ${labels.length} label: '
          '$shape.',
        );
      }

      final featureCount = channelFirst ? shape[1] : shape[2];
      final hasObjectness = featureCount == labels.length + 5;
      final classOffset = hasObjectness ? 5 : 4;
      final detectionCount = channelFirst ? shape[2] : shape[1];

      for (int detection = 0; detection < detectionCount; detection++) {
        final objectness = hasObjectness
            ? (channelFirst
                  ? (batch[4][detection] as num).toDouble()
                  : (batch[detection][4] as num).toDouble())
            : 1.0;

        for (int cls = 0; cls < labels.length; cls++) {
          final classScore = channelFirst
              ? (batch[classOffset + cls][detection] as num).toDouble()
              : (batch[detection][classOffset + cls] as num).toDouble();
          final score = objectness * classScore;
          if (score > bestScore) {
            bestScore = score;
            bestClassIndex = cls;
          }
        }
      }
    } else if (shape.length == 2 &&
        shape[0] == 1 &&
        shape[1] == labels.length) {
      final scores = output[0] as List;
      for (int i = 0; i < scores.length; i++) {
        final score = (scores[i] as num).toDouble();
        if (score > bestScore) {
          bestScore = score;
          bestClassIndex = i;
        }
      }
    } else {
      throw StateError(
        'Bentuk output model tidak didukung: $shape untuk ${labels.length} label.',
      );
    }

    final confidence = (bestScore <= 1.0 ? bestScore : bestScore / 100.0)
        .clamp(0.0, 1.0);
    final confidencePercent = confidence * 100;
    return YoloPrediction(
      label: confidence < minimumConfidence ? null : labels[bestClassIndex],
      confidencePercent: confidencePercent,
    );
  }
}
