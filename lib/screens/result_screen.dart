import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/scan_result.dart';
import '../providers/settings_provider.dart';
import '../services/language_service.dart';
import '../services/app_translations.dart';

// Couleurs de marque (identiques à toute l'appli)
const _brandBlue = Color(0xFF2563EB);
const _brandNavy = Color(0xFF1E3A5F);

class ResultScreen extends StatelessWidget {
  final ScanResult result;
  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = context.watch<SettingsProvider>().appLocale.languageCode;
    String t(String key) => AppTranslations.get(lang, key);
    final detectedName = LanguageService.langName(result.detectedLanguage);
    final targetName = LanguageService.langName(result.targetLanguage);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(t('result'),
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: cs.onSurface)),
        leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
            onPressed: () => context.push('/scan')),
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(children: [
          // Bandeau des langues
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: _brandBlue.withOpacity(0.1),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LangChip(
                      label: detectedName,
                      isSource: true,
                      primary: _brandBlue),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward,
                        size: 16, color: Color(0xFF64748B)),
                  ),
                  _LangChip(
                      label: targetName,
                      isTarget: true,
                      primary: _brandBlue),
                ]),
          ),
          // Image miniature
          if (result.imagePath != null &&
              File(result.imagePath!).existsSync())
            ClipRRect(
              child: Image.file(
                File(result.imagePath!),
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          // Onglets
          TabBar(
            labelColor: _brandBlue,
            unselectedLabelColor: cs.onSurfaceVariant,
            indicatorColor: _brandBlue,
            tabs: [
              Tab(text: t('original')),
              Tab(text: t('translation'))
            ],
          ),
          // Contenu des onglets
          Expanded(
            child: TabBarView(children: [
              _TextPanel(
                text: result.originalText,
                label: t('ocrText'),
                color: cs.surfaceContainerHighest,
                copyLabel: t('copy'),
                copiedLabel: t('copied'),
              ),
              _TextPanel(
                text: result.translatedText,
                label: t('translation'),
                color: cs.surfaceContainerHighest,
                showCopy: true,
                copyLabel: t('copy'),
                copiedLabel: t('copied'),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ---------- Widgets locaux ----------
class _LangChip extends StatelessWidget {
  final String label;
  final bool isSource, isTarget;
  final Color primary;
  const _LangChip(
      {required this.label,
        this.isSource = false,
        this.isTarget = false,
        required this.primary});
  @override
  Widget build(BuildContext context) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: isTarget
          ? primary.withOpacity(0.1)
          : const Color(0xFF059669).withOpacity(0.1),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(label,
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isTarget ? primary : const Color(0xFF059669))),
  );
}

class _TextPanel extends StatelessWidget {
  final String text, label, copyLabel, copiedLabel;
  final Color color;
  final bool showCopy;
  const _TextPanel(
      {required this.text,
        required this.label,
        required this.color,
        required this.copyLabel,
        required this.copiedLabel,
        this.showCopy = false});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: color,
      padding: const EdgeInsets.all(16),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant)),
              const Spacer(),
              if (showCopy)
                TextButton.icon(
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: Text(copyLabel),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(copiedLabel)));
                  },
                ),
            ]),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  text.isEmpty ? '...' : text,
                  style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: cs.onSurface),
                ),
              ),
            ),
          ]),
    );
  }
}