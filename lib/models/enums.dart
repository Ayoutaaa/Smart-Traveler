enum TargetLanguage {
  english('en', 'English'),
  spanish('es', 'Español'),
  french('fr', 'Français'),
  german('de', 'Deutsch'),
  italian('it', 'Italiano'),
  portuguese('pt', 'Português'),
  russian('ru', 'Русский'),
  chinese('zh', '中文'),
  japanese('ja', '日本語'),
  korean('ko', '한국어'),
  arabic('ar', 'العربية'),
  hindi('hi', 'हिन्दी'),
  thai('th', 'ไทย'),
  vietnamese('vi', 'Tiếng Việt'),
  turkish('tr', 'Türkçe');

  final String code;
  final String displayName;

  const TargetLanguage(this.code, this.displayName);

  @override
  String toString() => displayName;
}

extension TargetLanguageExt on String {
  TargetLanguage toTargetLanguage() {
    try {
      return TargetLanguage.values.firstWhere(
            (lang) => lang.code == this,
        orElse: () => TargetLanguage.english,
      );
    } catch (_) {
      return TargetLanguage.english;
    }
  }
}