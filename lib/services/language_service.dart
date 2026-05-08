import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';

class LanguageService {
  final LanguageIdentifier _identifier =
  LanguageIdentifier(confidenceThreshold: 0.5);

  Future<String> detectLanguage(String text) async {
    if (text.trim().isEmpty) return 'en';
    try {
      final lang = await _identifier.identifyLanguage(text);
      return (lang.isEmpty || lang == 'und') ? 'en' : lang;
    } catch (_) {
      return 'en';
    }
  }

  void dispose() {
    _identifier.close();
  }

  static String langName(String code) {
    const names = {
      'fr': 'Français',
      'en': 'English',
      'es': 'Español',
      'de': 'Deutsch',
      'it': 'Italiano',
      'pt': 'Português',
      'ru': 'Русский',
      'zh': '中文',
      'ja': '日本語',
      'ko': '한국어',
      'ar': 'العربية',
      'hi': 'हिन्दी',
      'th': 'ไทย',
      'vi': 'Tiếng Việt',
      'tr': 'Türkçe',
    };
    return names[code] ?? code.toUpperCase();
  }

  static const Map<String, String> allLanguages = {
    'fr': 'Français',
    'en': 'English',
    'es': 'Español',
    'de': 'Deutsch',
    'it': 'Italiano',
    'pt': 'Português',
    'ru': 'Русский',
    'zh': '中文',
    'ja': '日本語',
    'ko': '한국어',
    'ar': 'العربية',
    'hi': 'हिन्दी',
    'th': 'ไทย',
    'vi': 'Tiếng Việt',
    'tr': 'Türkçe',
  };
}