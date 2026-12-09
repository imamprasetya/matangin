import 'dart:io';
import 'package:flutter/material.dart';
import '../models/detection_result.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/ripeness_badge.dart';

class ResultScreen extends StatelessWidget {
  final DetectionResult result;
  final Function(DetectionResult) onSaveResult;

  const ResultScreen({
    super.key,
    required this.result,
    required this.onSaveResult,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Hasil Deteksi'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              // Foto Hasil Deteksi
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: result.isAsset
                      ? Image.asset(result.imagePath, fit: BoxFit.contain)
                      : Image.file(File(result.imagePath), fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 18),

              // Card Objek Terdeteksi
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.fruitName == 'Tidak dikenali'
                          ? 'BUAH TIDAK DIKENALI'
                          : 'OBJEK TERDETEKSI',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          result.fruitName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        RipenessBadge(ripeness: result.ripeness),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tingkat Keyakinan (Confidence)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tingkat Keyakinan (Confidence)',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          '${result.confidence.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: result.confidence / 100,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE5E7EB),
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kotak Informasi & Saran
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: AppColors.primaryDark,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Informasi & Saran',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            result.advice,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Tombol "Deteksi Ulang"
              PrimaryButton(
                label: 'Deteksi Ulang',
                icon: Icons.refresh_rounded,
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 10),

              // Tombol "Simpan ke Riwayat"
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    onSaveResult(result);
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.cardWhite,
                    foregroundColor: AppColors.primaryDark,
                    side: const BorderSide(color: AppColors.borderLight),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.bookmark_border_rounded, size: 20),
                  label: const Text(
                    'Simpan ke Riwayat',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
