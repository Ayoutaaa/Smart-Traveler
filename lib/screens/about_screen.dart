import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../services/app_translations.dart';

// Accents de marque communs avec la HomeScreen
const _brandBlue = Color(0xFF2563EB);
const _brandNavy = Color(0xFF1E3A5F);

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme; // 🔁 couleurs adaptatives
    final lang = context.watch<SettingsProvider>().appLocale.languageCode;
    String t(String key) => AppTranslations.get(lang, key);

    return Scaffold(
      backgroundColor: cs.surface, // fond automatique (clair/sombre)
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(t('about'),
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: cs.onSurface)),
        leading: BackButton(color: cs.onSurface),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Logo (dégradé de marque)
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [_brandNavy, _brandBlue]),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                    color: _brandBlue.withOpacity(0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 12))
              ],
            ),
            child: const Icon(Icons.translate_rounded,
                size: 54, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text('Smart Traveler',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface)),
          const SizedBox(height: 6),
          Text(t('version'),
              style: TextStyle(
                  fontSize: 13, color: cs.onSurfaceVariant)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Text(t('appDescription'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14,
                    color: cs.onSurfaceVariant,
                    height: 1.6)),
          ),
          const SizedBox(height: 28),

          // Technologies
          _sectionTitle(t('technologies'), cs),
          const SizedBox(height: 12),
          _buildTechList(cs, t),
          const SizedBox(height: 28),

          // Fonctionnalités (avec les couleurs de la HomeScreen)
          _sectionTitle(t('features'), cs),
          const SizedBox(height: 12),
          _buildFeaturesList(cs, t),
          const SizedBox(height: 28),

          // Langues supportées
          _sectionTitle(t('supportedLangs'), cs),
          const SizedBox(height: 12),
          _buildLanguagesGrid(cs),
          const SizedBox(height: 28),

          // Contact
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _brandBlue.withOpacity(0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _brandBlue.withOpacity(0.15)),
            ),
            child: Column(children: [
              Icon(Icons.mail_outline_rounded,
                  color: _brandBlue, size: 32),
              const SizedBox(height: 8),
              Text(t('contact'),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface)),
              const SizedBox(height: 4),
              Text('contact@smarttraveler.app',
                  style: TextStyle(
                      fontSize: 14, color: _brandBlue)),
            ]),
          ),
          const SizedBox(height: 28),

          // Footer
          Text(t('madeWithLove'),
              style: TextStyle(
                  fontSize: 13, color: cs.onSurfaceVariant)),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _sectionTitle(String title, ColorScheme cs) => Align(
    alignment: Alignment.centerLeft,
    child: Text(title,
        style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: cs.onSurface)),
  );

  // Liste des technologies (icônes colorées comme avant)
  Widget _buildTechList(ColorScheme cs, String Function(String) t) {
    final techs = [
      _Tech('Google ML Kit', t('techOcr'), Icons.text_fields_rounded,
          const Color(0xFF4285F4)),
      _Tech('Google ML Kit', t('techDetect'), Icons.language_rounded,
          const Color(0xFF0F9D58)),
      _Tech('Google ML Kit', t('techTranslate'),
          Icons.translate_rounded, const Color(0xFFDB4437)),
      _Tech('Geolocator', t('techGeo'), Icons.location_on_rounded,
          const Color(0xFFD97706)),
      _Tech('Flutter', t('techFlutter'), Icons.flutter_dash_rounded,
          const Color(0xFF02569B)),
    ];
    return Column(
        children:
        techs.map((t) => _TechCard(tech: t, cs: cs)).toList());
  }

  // Fonctionnalités alignées sur le style de la HomeScreen
  Widget _buildFeaturesList(ColorScheme cs, String Function(String) t) {
    final features = [
      _Feature(Icons.document_scanner_rounded, t('featScan'),
          t('featScanDesc'), _brandBlue),
      _Feature(Icons.camera_alt_rounded, t('featTranslate'),
          t('featTranslateDesc'), _brandNavy),
      _Feature(Icons.travel_explore_rounded, t('history'),
          t('featHistoryDesc'), const Color(0xFF3B82F6)),
      _Feature(Icons.location_on_rounded, t('featGeo'),
          t('featGeoDesc'), const Color(0xFF0F172A)),
      _Feature(Icons.dark_mode_rounded, t('darkMode'),
          t('featDarkDesc'), const Color(0xFF64748B)),
    ];
    return _SettingsCard(
        cs: cs,
        children: features
            .map((f) => _FeatureTile(feature: f, cs: cs))
            .toList());
  }

  Widget _buildLanguagesGrid(ColorScheme cs) {
    const langs = [
      'Français', 'English', 'Español', 'Deutsch', 'Italiano',
      'Português', 'Русский', '中文', '日本語', '한국어',
      'العربية', 'हिन्दी', 'ไทย', 'Tiếng Việt', 'Türkçe'
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: langs
          .map((l) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border:
          Border.all(color: cs.outlineVariant),
        ),
        child: Text(l,
            style: TextStyle(
                fontSize: 13,
                color: cs.onSurface,
                fontWeight: FontWeight.w500)),
      ))
          .toList(),
    );
  }
}

// ---------- Classes privées (adaptatives) ----------
class _Tech {
  final String name, description;
  final IconData icon;
  final Color color;
  const _Tech(this.name, this.description, this.icon, this.color);
}

class _Feature {
  final IconData icon;
  final String title, description;
  final Color color;
  const _Feature(this.icon, this.title, this.description, this.color);
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final ColorScheme cs;
  const _SettingsCard({required this.children, required this.cs});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: cs.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: cs.outlineVariant),
    ),
    child: Column(children: children),
  );
}

class _TechCard extends StatelessWidget {
  final _Tech tech;
  final ColorScheme cs;
  const _TechCard({required this.tech, required this.cs});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: cs.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: cs.outlineVariant),
    ),
    child: Row(children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: tech.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10)),
        child: Icon(tech.icon, color: tech.color, size: 20),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tech.name,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface)),
              Text(tech.description,
                  style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurfaceVariant)),
            ]),
      ),
    ]),
  );
}

class _FeatureTile extends StatelessWidget {
  final _Feature feature;
  final ColorScheme cs;
  const _FeatureTile({required this.feature, required this.cs});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
          color: feature.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10)),
      child:
      Icon(feature.icon, color: feature.color, size: 18),
    ),
    title: Text(feature.title,
        style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: cs.onSurface)),
    subtitle: Text(feature.description,
        style: TextStyle(
            fontSize: 12, color: cs.onSurfaceVariant)),
  );
}