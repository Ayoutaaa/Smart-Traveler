import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

import '../providers/travel_provider.dart';
import '../providers/settings_provider.dart';
import '../services/ocr_service.dart';
import '../services/language_service.dart';
import '../services/translation_service.dart';
import '../services/notification_service.dart';
import '../services/app_translations.dart';
import '../models/scan_result.dart';

// Couleurs de marque (identiques à toute l’appli)
const _brandBlue = Color(0xFF2563EB);
const _brandNavy = Color(0xFF1E3A5F);

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();
  final _ocrService = OcrService();
  final _langService = LanguageService();
  final _transService = TranslationService();

  String? _imagePath;
  bool _isLoading = false;
  String _status = '';
  String _selectedTargetLang = 'en';

  @override
  void initState() {
    super.initState();
    _selectedTargetLang = context.read<SettingsProvider>().targetLang;
  }

  @override
  void dispose() {
    _ocrService.dispose();
    _langService.dispose();
    _transService.dispose();
    super.dispose();
  }

  Future<void> _process(ImageSource source) async {
    if (_isLoading) return;
    final lang = context.read<SettingsProvider>().appLocale.languageCode;
    String t(String key) => AppTranslations.get(lang, key);

    setState(() { _imagePath = null; _isLoading = true; _status = t('opening'); });

    try {
      final img = await _picker.pickImage(source: source, imageQuality: 90);
      if (img == null) { if (mounted) setState(() => _isLoading = false); return; }
      if (!mounted) return;
      setState(() { _imagePath = img.path; _status = t('extracting'); });

      final ocrResult = await _ocrService.extractText(img.path);
      if (ocrResult.isEmpty) {
        if (mounted) setState(() { _status = t('noText'); _isLoading = false; });
        return;
      }
      if (!mounted) return;
      setState(() => _status = t('detecting'));

      final detected = await _langService.detectLanguage(ocrResult.fullText);
      if (!mounted) return;
      setState(() => _status = t('translating'));

      final targetLang = _selectedTargetLang;
      String translated;
      if (detected == targetLang) {
        translated = t('sameLanguage');
      } else {
        translated = await _transService.translate(
          text: ocrResult.fullText,
          sourceLanguage: detected,
          targetLanguage: targetLang,
        );
      }

      final scan = ScanResult(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        originalText: ocrResult.fullText,
        translatedText: translated,
        detectedLanguage: detected,
        targetLanguage: targetLang,
        category: source == ImageSource.camera ? 'camera' : 'image',
        timestamp: DateTime.now(),
        imagePath: img.path,
        isFavorite: false,
      );

      try { Vibration.vibrate(duration: 200); } catch (_) {}
      try {
        await NotificationService().show(
          title: t('translationDone'),
          body: '${t('translatedIn')} ${LanguageService.langName(targetLang)}',
        );
      } catch (_) {}

      if (mounted) {
        final travel = context.read<TravelProvider>();
        travel.addScanToHistory(scan);
        travel.setLastScanResult(scan);
        try { context.go('/'); } catch (_) {}
      }
    } catch (e) {
      debugPrint('ScanScreen error: $e');
      if (mounted) setState(() { _status = '${AppTranslations.get(context.read<SettingsProvider>().appLocale.languageCode, 'error')}: $e'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = context.watch<SettingsProvider>().appLocale.languageCode;
    String t(String key) => AppTranslations.get(lang, key);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(t('scanAndTranslate'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
        leading: IconButton(icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface), onPressed: () => context.push('/')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t('translateTo'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 10),
          Consumer<SettingsProvider>(
            builder: (context, settings, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  border: Border.all(color: cs.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedTargetLang,
                    isExpanded: true,
                    dropdownColor: cs.surfaceContainerHighest,
                    style: TextStyle(color: cs.onSurface),
                    iconEnabledColor: cs.onSurface,
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _selectedTargetLang = v);
                        settings.setTargetLang(v);
                      }
                    },
                    items: LanguageService.allLanguages.entries
                        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                        .toList(),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: _isLoading ? null : () => _process(ImageSource.camera),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: _isLoading ? _brandBlue.withOpacity(0.5) : _brandBlue,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(children: [
                    const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 32),
                    const SizedBox(height: 8),
                    Text(t('camera'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: _isLoading ? null : () => _process(ImageSource.gallery),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: _isLoading ? const Color(0xFF0F172A).withOpacity(0.5) : const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(children: [
                    const Icon(Icons.photo_library_rounded, color: Colors.white, size: 32),
                    const SizedBox(height: 8),
                    Text(t('gallery'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 24),
          if (_imagePath != null)
            ClipRRect(borderRadius: BorderRadius.circular(16),
                child: Image.file(File(_imagePath!), height: 220, width: double.infinity, fit: BoxFit.cover)),
          const SizedBox(height: 20),
          if (_isLoading)
            Center(child: Column(children: [
              CircularProgressIndicator(color: _brandBlue),
              const SizedBox(height: 12),
              Text(t('processing'), style: TextStyle(color: cs.onSurfaceVariant)),
            ]))
          else if (_status.isNotEmpty)
            Center(child: Padding(padding: const EdgeInsets.all(16),
                child: Text(_status, style: const TextStyle(color: Color(0xFFEF4444)))))
          else
            _buildEmptyState(cs, t),
        ]),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme cs, String Function(String) t) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 60),
    decoration: BoxDecoration(
      color: cs.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: cs.outlineVariant),
    ),
    child: Column(children: [
      Icon(Icons.image_search_rounded, size: 54, color: _brandBlue.withOpacity(0.4)),
      const SizedBox(height: 14),
      Text(t('selectImage'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface)),
      const SizedBox(height: 6),
      Text(t('selectImageDesc'), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
    ]),
  );
}