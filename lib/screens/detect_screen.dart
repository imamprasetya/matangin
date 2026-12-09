import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/detection_result.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import 'analyzing_screen.dart';

class DetectScreen extends StatelessWidget {
  final VoidCallback onBackToHome;
  final Function(DetectionResult) onSaveResult;

  const DetectScreen({
    super.key,
    required this.onBackToHome,
    required this.onSaveResult,
  });

  Future<void> _pickImage(
    BuildContext context,
    ImageSource source,
  ) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      imageQuality: 90,
    );

    if (image == null || !context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnalyzingScreen(
          imagePath: image.path,
          isAsset: false,
          onSaveResult: onSaveResult,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: onBackToHome,
        ),
        title: const Text('Deteksi Buah'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Ambil atau pilih foto buah',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Gunakan foto yang jelas dengan buah sebagai objek utama.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 72,
                  color: AppColors.primaryDark,
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Ambil dari Kamera',
                icon: Icons.photo_camera_rounded,
                onPressed: () => _pickImage(context, ImageSource.camera),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(context, ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Pilih dari Galeri'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
