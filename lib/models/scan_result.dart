class ScanResult {
  final String id;
  final String originalText;
  final String translatedText;
  final String detectedLanguage;
  final String targetLanguage;
  final String category;
  final DateTime timestamp;
  final String? imagePath;
  bool isFavorite;

  ScanResult({
    required this.id,
    required this.originalText,
    required this.translatedText,
    required this.detectedLanguage,
    required this.targetLanguage,
    required this.category,
    required this.timestamp,
    this.imagePath,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'originalText': originalText,
    'translatedText': translatedText,
    'detectedLanguage': detectedLanguage,
    'targetLanguage': targetLanguage,
    'category': category,
    'timestamp': timestamp.toIso8601String(),
    'imagePath': imagePath,
    'isFavorite': isFavorite,
  };

  factory ScanResult.fromJson(Map<String, dynamic> json) => ScanResult(
    id: json['id'] as String,
    originalText: json['originalText'] as String,
    translatedText: json['translatedText'] as String,
    detectedLanguage: json['detectedLanguage'] as String,
    targetLanguage: json['targetLanguage'] as String,
    category: json['category'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    imagePath: json['imagePath'] as String?,
    isFavorite: json['isFavorite'] as bool? ?? false,
  );
}