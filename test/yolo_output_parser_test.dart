import 'package:flutter_test/flutter_test.dart';
import 'package:matangin/services/yolo_output_parser.dart';

void main() {
  const labels = [
    'pisang_busuk',
    'pisang_matang',
    'pisang_mentah',
    'pisang_terlalu_matang',
  ];
  const parser = YoloOutputParser(labels: labels);

  test('rejects a low-confidence prediction', () {
    final result = parser.parse(
      [
        [
          [0.0],
          [0.0],
          [0.0],
          [0.0],
          [0.03],
          [0.01],
          [0.0],
          [0.0],
        ],
      ],
      [1, 8, 1],
    );

    expect(result.label, isNull);
    expect(result.confidencePercent, closeTo(3.0, 0.001));
  });

  test('reads channel-last YOLO output', () {
    final result = parser.parse(
      [
        [
          [0, 0, 0, 0, 0.7, 0.1, 0.1, 0.1],
          [0, 0, 0, 0, 0.1, 0.8, 0.1, 0.1],
        ],
      ],
      [1, 2, 8],
    );

    expect(result.label, 'pisang_matang');
    expect(result.confidencePercent, closeTo(80.0, 0.001));
  });
}
