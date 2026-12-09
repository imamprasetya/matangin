import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/detection_result.dart';
import 'yolo_output_parser.dart';

class YoloService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  int _inputWidth = 640;
  int _inputHeight = 640;
  bool _channelsFirst = false;

  bool get isLoaded => _interpreter != null;

  Future<void> loadModel({
    String modelPath = 'assets/models/best_float16.tflite',
    String labelsPath = 'assets/models/labels.txt',
  }) async {
    if (_interpreter != null) return;

    final rawLabels = await rootBundle.loadString(labelsPath);
    _labels = rawLabels
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final options = InterpreterOptions()..threads = 4;
    _interpreter = await Interpreter.fromAsset(modelPath, options: options);

    final inputTensor = _interpreter!.getInputTensor(0);
    final inputShape = inputTensor.shape;
    if (inputShape.length == 4 &&
        inputShape[0] == 1 &&
        inputShape[3] == 3 &&
        inputShape[1] > 0 &&
        inputShape[2] > 0) {
      _inputHeight = inputShape[1];
      _inputWidth = inputShape[2];
      _channelsFirst = false;
    } else if (inputShape.length == 4 &&
        inputShape[0] == 1 &&
        inputShape[1] == 3 &&
        inputShape[2] > 0 &&
        inputShape[3] > 0) {
      _inputHeight = inputShape[2];
      _inputWidth = inputShape[3];
      _channelsFirst = true;
    } else {
      _interpreter!.close();
      _interpreter = null;
      throw StateError(
        'Bentuk input model tidak didukung: $inputShape. '
        'Model harus menerima gambar RGB dalam format '
        '[1, tinggi, lebar, 3] atau [1, 3, tinggi, lebar].',
      );
    }
  }

  Future<img.Image?> _decodeImage(
    String imagePath, {
    required bool isAsset,
  }) async {
    if (isAsset) {
      final byteData = await rootBundle.load(imagePath);
      return img.decodeImage(byteData.buffer.asUint8List());
    } else {
      final bytes = await File(imagePath).readAsBytes();
      return img.decodeImage(bytes);
    }
  }

  Float32List _preprocessImage(img.Image source) {
    final resized = img.copyResize(
      source,
      width: _inputWidth,
      height: _inputHeight,
      interpolation: img.Interpolation.linear,
    );

    final planeSize = _inputWidth * _inputHeight;
    final inputBuffer = Float32List(planeSize * 3);
    int pixelIndex = 0;

    for (int y = 0; y < _inputHeight; y++) {
      for (int x = 0; x < _inputWidth; x++) {
        final pixel = resized.getPixel(x, y);
        final red = pixel.r / 255.0;
        final green = pixel.g / 255.0;
        final blue = pixel.b / 255.0;
        if (_channelsFirst) {
          inputBuffer[pixelIndex] = red;
          inputBuffer[planeSize + pixelIndex] = green;
          inputBuffer[2 * planeSize + pixelIndex] = blue;
        } else {
          final rgbIndex = pixelIndex * 3;
          inputBuffer[rgbIndex] = red;
          inputBuffer[rgbIndex + 1] = green;
          inputBuffer[rgbIndex + 2] = blue;
        }
        pixelIndex++;
      }
    }

    return inputBuffer;
  }

  /// Menjalankan deteksi dan mengembalikan DetectionResult.
  /// Jika model belum siap atau label kosong, akan melempar exception agar bisa ditangani UI.
  Future<DetectionResult> detectFruit({
    required String imagePath,
    required bool isAsset,
  }) async {
    if (_interpreter == null) {
      await loadModel();
    }

    final decoded = await _decodeImage(imagePath, isAsset: isAsset);
    if (decoded == null) {
      throw Exception('Gagal membaca gambar untuk dianalisis.');
    }

    final inputTensor = _interpreter!.getInputTensor(0);
    final inputShape = inputTensor.shape;
    final outputTensor = _interpreter!.getOutputTensor(0);
    final outputShape = outputTensor.shape;

    final inputTensorData = _preprocessImage(decoded);
    if (inputTensorData.length != inputTensor.numElements()) {
      throw StateError(
        'Jumlah elemen input gambar (${inputTensorData.length}) tidak cocok '
        'dengan tensor model (${inputTensor.numElements()}; bentuk $inputShape).',
      );
    }

    final reshapedInput = inputTensorData.reshape(inputShape);
    final outputBuffer = _createZeroBuffer(outputShape);

    try {
      _interpreter!.run(reshapedInput, outputBuffer);
    } on ArgumentError catch (error) {
      throw StateError(
        'Input gambar tidak cocok dengan tensor model '
        '(bentuk $inputShape, tipe ${inputTensor.type.name}; '
        'output $outputShape, tipe ${outputTensor.type.name}): $error',
      );
    }

    final parsed = YoloOutputParser(
      labels: _labels,
    ).parse(outputBuffer, outputShape);
    final label = parsed.label;
    final labelParts = label == null ? null : _splitLabel(label);

    return DetectionResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fruitName: labelParts?.fruitName ?? 'Tidak dikenali',
      ripeness: labelParts?.ripeness ?? 'Tidak terdeteksi',
      confidence: parsed.confidencePercent,
      detectedAt: DateTime.now(),
      imagePath: imagePath,
      isAsset: isAsset,
      advice: _buildAdvice(
        labelParts?.fruitName ?? 'buah',
        labelParts?.ripeness ?? 'Tidak terdeteksi',
      ),
    );
  }

  dynamic _createZeroBuffer(List<int> shape) {
    if (shape.length == 1) {
      return List<double>.filled(shape[0], 0.0);
    }
    return List.generate(shape[0], (_) => _createZeroBuffer(shape.sublist(1)));
  }

  _LabelParts _splitLabel(String raw) {
    final normalized = raw.replaceAll('-', '_').toLowerCase();

    String fruit = 'Pisang';
    if (normalized.contains('mangga') || normalized.contains('mango')) {
      fruit = 'Mangga';
    } else if (normalized.contains('pisang') || normalized.contains('banana')) {
      fruit = 'Pisang';
    }

    String ripeness = 'Matang';
    if (normalized.contains('terlalu_matang') ||
        normalized.contains('overripe') ||
        normalized.contains('busuk')) {
      ripeness = 'Terlalu Matang';
    } else if (normalized.contains('mentah') || normalized.contains('unripe')) {
      ripeness = 'Mentah';
    } else if (normalized.contains('matang') || normalized.contains('ripe')) {
      ripeness = 'Matang';
    }

    return _LabelParts(fruitName: fruit, ripeness: ripeness);
  }

  String _buildAdvice(String fruit, String ripeness) {
    switch (ripeness) {
      case 'Matang':
        return 'Buah $fruit berada pada kondisi optimal untuk dikonsumsi langsung dengan cita rasa dan tekstur yang pas.';
      case 'Mentah':
        return 'Buah $fruit masih mentah. Simpan di suhu ruang beberapa hari hingga matang sebelum dikonsumsi.';
      case 'Terlalu Matang':
        return 'Buah $fruit sudah terlalu matang. Sebaiknya segera dikonsumsi atau diolah agar tidak terbuang.';
      case 'Tidak terdeteksi':
        return 'Model belum cukup yakin bahwa gambar menunjukkan buah. Coba foto buah dengan jelas, dekat, dan pencahayaan yang baik.';
      default:
        return 'Periksa kondisi fisik buah $fruit sebelum disimpan atau dikonsumsi.';
    }
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}

class _LabelParts {
  final String fruitName;
  final String ripeness;

  _LabelParts({required this.fruitName, required this.ripeness});
}
