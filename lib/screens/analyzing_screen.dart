import 'dart:io';
import 'package:flutter/material.dart';
import '../models/detection_result.dart';
import '../services/yolo_service.dart';
import '../theme.dart';
import 'result_screen.dart';

class AnalyzingScreen extends StatefulWidget {
  final String imagePath;
  final bool isAsset;
  final String? sampleFruitHint;
  final String? sampleRipenessHint;
  final Function(DetectionResult) onSaveResult;

  const AnalyzingScreen({
    super.key,
    required this.imagePath,
    required this.isAsset,
    this.sampleFruitHint,
    this.sampleRipenessHint,
    required this.onSaveResult,
  });

  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen> {
  final YoloService _yoloService = YoloService();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _runInference();
  }

  Future<void> _runInference() async {
    setState(() => _errorMessage = null);

    try {
      final result = await _yoloService.detectFruit(
        imagePath: widget.imagePath,
        isAsset: widget.isAsset,
        fallbackFruit: widget.sampleFruitHint,
        fallbackRipeness: widget.sampleRipenessHint,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ResultScreen(result: result, onSaveResult: widget.onSaveResult),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Gagal memproses gambar dengan model YOLO.\nPastikan file model & labels tersedia di folder assets.\n\nDetail: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Analisis Buah'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _errorMessage != null
              ? _buildErrorView(context)
              : _buildLoadingView(),
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            width: 220,
            height: 220,
            child: widget.isAsset
                ? Image.asset(widget.imagePath, fit: BoxFit.contain)
                : Image.file(File(widget.imagePath), fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primaryDark,
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Model YOLOv8 Running...',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Sedang Menganalisis Buah',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sedang mengekstraksi fitur visual untuk menentukan jenis\ndan tingkat kematangan buah',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.textMuted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: const LinearProgressIndicator(
            minHeight: 8,
            backgroundColor: Color(0xFFD1D5DB),
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorView(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 44,
            ),
            const SizedBox(height: 12),
            const Text(
              'Analisis Gagal',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _runInference,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Coba Lagi'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
