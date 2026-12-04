class DetectionResult {
  final String id;
  final String fruitName; // Contoh: "Pisang", "Mangga"
  final String ripeness; // Contoh: "Matang", "Mentah", "Terlalu Matang"
  final double confidence; // Contoh: 94.2
  final DateTime detectedAt;
  final String imagePath; // Path file atau asset sampel
  final bool isAsset; // True jika memakai gambar sampel bawaan
  final String advice;

  DetectionResult({
    required this.id,
    required this.fruitName,
    required this.ripeness,
    required this.confidence,
    required this.detectedAt,
    required this.imagePath,
    this.isAsset = false,
    required this.advice,
  });

  String get formattedDate {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${detectedAt.day} ${months[detectedAt.month - 1]}${detectedAt.year}';
  }

  String get formattedTime {
    final h = detectedAt.hour.toString().padLeft(2, '0');
    final m = detectedAt.minute.toString().padLeft(2, '0');
    return '$h:$m WIB';
  }
}
