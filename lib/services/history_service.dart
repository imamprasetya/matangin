import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/detection_result.dart';

class HistoryService {
  static const String _storageKey = 'patang_detection_history_v1';

  Future<List<DetectionResult>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? [];
    final items = <DetectionResult>[];

    for (final item in rawList) {
      try {
        items.add(DetectionResult.fromJson(item));
      } catch (_) {
        // Abaikan data lama atau rusak tanpa menghentikan seluruh riwayat.
      }
    }

    items.sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
    return items;
  }

  Future<void> _saveList(List<DetectionResult> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = items.map((e) => e.toJson()).toList();
    await prefs.setStringList(_storageKey, encoded);
  }

  /// Menyalin gambar non-asset ke folder permanen aplikasi agar aman dibaca ulang.
  Future<String> persistImageIfNeeded(
    String sourcePath, {
    required bool isAsset,
  }) async {
    if (isAsset) return sourcePath;

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) return sourcePath;

    final appDir = await getApplicationDocumentsDirectory();
    final historyImagesDir = Directory(p.join(appDir.path, 'history_images'));
    if (!await historyImagesDir.exists()) {
      await historyImagesDir.create(recursive: true);
    }

    final ext = p.extension(sourcePath).isNotEmpty
        ? p.extension(sourcePath)
        : '.jpg';
    final fileName =
        'img_${DateTime.now().microsecondsSinceEpoch}${p.basename(sourceFile.path).hashCode.abs()}$ext';
    final savedFile = await sourceFile.copy(
      p.join(historyImagesDir.path, fileName),
    );
    return savedFile.path;
  }

  Future<List<DetectionResult>> addDetection(DetectionResult result) async {
    final currentList = await loadHistory();
    final persistedImagePath = await persistImageIfNeeded(
      result.imagePath,
      isAsset: result.isAsset,
    );

    final updatedItem = DetectionResult(
      id: result.id,
      fruitName: result.fruitName,
      ripeness: result.ripeness,
      confidence: result.confidence,
      detectedAt: result.detectedAt,
      imagePath: persistedImagePath,
      isAsset: result.isAsset,
      advice: result.advice,
    );

    currentList.insert(0, updatedItem);
    await _saveList(currentList);
    return currentList;
  }

  Future<List<DetectionResult>> deleteById(String id) async {
    final currentList = await loadHistory();
    final target = currentList.where((e) => e.id == id).toList();

    for (final item in target) {
      if (!item.isAsset) {
        final file = File(item.imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
    }

    currentList.removeWhere((e) => e.id == id);
    await _saveList(currentList);
    return currentList;
  }

  Future<void> clearAll() async {
    final currentList = await loadHistory();
    for (final item in currentList) {
      if (!item.isAsset) {
        final file = File(item.imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
