import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslationService {
  TranslateLanguage _toLang(String code) {
    switch (code.toLowerCase()) {
      case 'fr': return TranslateLanguage.french;
      case 'en': return TranslateLanguage.english;
      case 'es': return TranslateLanguage.spanish;
      case 'de': return TranslateLanguage.german;
      case 'it': return TranslateLanguage.italian;
      case 'pt': return TranslateLanguage.portuguese;
      case 'ru': return TranslateLanguage.russian;
      case 'zh': return TranslateLanguage.chinese;
      case 'ja': return TranslateLanguage.japanese;
      case 'ko': return TranslateLanguage.korean;
      case 'ar': return TranslateLanguage.arabic;
      case 'hi': return TranslateLanguage.hindi;
      case 'th': return TranslateLanguage.thai;
      case 'vi': return TranslateLanguage.vietnamese;
      case 'tr': return TranslateLanguage.turkish;
      default: return TranslateLanguage.english;
    }
  }

  Future<bool> ensureModelDownloaded(String languageCode) async {
    try {
      final lang = _toLang(languageCode);
      final manager = OnDeviceTranslatorModelManager();
      final ok = await manager.downloadModel(lang.bcpCode);
      print(ok ? '✅ Modèle ${lang.bcpCode} OK' : '❌ Échec ${lang.bcpCode}');
      return ok;
    } catch (e) {
      print('❌ Exception téléchargement $languageCode: $e');
      return false;
    }
  }

  Future<String> _translateSingle(String text, String src, String tgt) async {
    if (text.trim().isEmpty) return text;

    OnDeviceTranslator? translator;
    try {
      translator = OnDeviceTranslator(
        sourceLanguage: _toLang(src),
        targetLanguage: _toLang(tgt),
      );
      final result = await translator.translateText(text).timeout(
        const Duration(seconds: 25),
        onTimeout: () => text,
      );
      return result.isNotEmpty ? result : text;
    } catch (e) {
      print('⚠️ Erreur traduction: $e');
      return text;
    } finally {
      try { translator?.close(); } catch (_) {}
    }
  }

  Future<String> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (text.trim().isEmpty) return '';
    if (sourceLanguage == targetLanguage) return text;

    final srcOk = await ensureModelDownloaded(sourceLanguage);
    final tgtOk = await ensureModelDownloaded(targetLanguage);
    if (!srcOk || !tgtOk) return text;

    final lines = text.split('\n');
    final List<String> translatedLines = [];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        translatedLines.add('');
      } else {
        final translated = await _translateSingle(line, sourceLanguage, targetLanguage);
        translatedLines.add(translated);
      }
    }

    return translatedLines.join('\n');
  }

  void dispose() {}
}