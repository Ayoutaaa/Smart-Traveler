import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/travel_provider.dart';
import '../providers/settings_provider.dart';
import '../services/language_service.dart';
import '../services/app_translations.dart';

// Accents de marque (indépendants du thème)
const _brandBlue    = Color(0xFF2563EB);
const _brandNavy    = Color(0xFF1E3A5F);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    switch (index) {
      case 1: context.push('/scan'); break;
      case 2: context.push('/history'); break;
      case 3: context.push('/settings'); break;
      default: setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final travel = context.watch<TravelProvider>();
    final cs = Theme.of(context).colorScheme;      // 🎨 couleurs adaptatives
    final lang = context.watch<SettingsProvider>().appLocale.languageCode;
    String t(String key) => AppTranslations.get(lang, key);

    return Scaffold(
      backgroundColor: cs.surface,                // fond automatique
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(travel, cs, t)),
            SliverToBoxAdapter(child: _buildHeroCard(t)),
            SliverToBoxAdapter(child: _sectionTitle(t('features'), cs)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                delegate: SliverChildListDelegate([
                  _FeatureCard(icon: Icons.document_scanner_rounded, label: t('scanImage'), subtitle: t('scanImageDesc'), color: _brandBlue, onTap: () => context.push('/scan'), cs: cs),
                  _FeatureCard(icon: Icons.camera_alt_rounded, label: t('liveCamera'), subtitle: t('liveCameraDesc'), color: _brandNavy, onTap: () => context.push('/overlay'), cs: cs),
                  _FeatureCard(icon: Icons.travel_explore_rounded, label: t('history'), subtitle: t('historyDesc'), color: const Color(0xFF3B82F6), onTap: () => context.push('/history'), cs: cs),
                  _FeatureCard(icon: Icons.info_outline_rounded, label: t('aboutShort'), subtitle: t('aboutShortDesc'), color: const Color(0xFF0F172A), onTap: () => context.push('/about'), cs: cs),
                ]),
              ),
            ),
            SliverToBoxAdapter(child: _sectionTitle(t('availableLangs'), cs)),
            SliverToBoxAdapter(child: _buildLanguages(cs)),
            SliverToBoxAdapter(child: _buildStats(travel, cs, t)),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
          boxShadow: [BoxShadow(color: _brandBlue.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _onNavTap,
            indicatorColor: _brandBlue.withOpacity(0.12),
            backgroundColor: Colors.transparent,
            elevation: 0,
            destinations: [
              NavigationDestination(icon: const Icon(Icons.home_rounded), selectedIcon: Icon(Icons.home_rounded, color: _brandBlue), label: t('home')),
              NavigationDestination(icon: const Icon(Icons.document_scanner_rounded), selectedIcon: Icon(Icons.document_scanner_rounded, color: _brandBlue), label: t('scanner')),
              NavigationDestination(icon: const Icon(Icons.travel_explore_rounded), selectedIcon: Icon(Icons.travel_explore_rounded, color: _brandBlue), label: t('history')),
              NavigationDestination(icon: const Icon(Icons.settings_rounded), selectedIcon: Icon(Icons.settings_rounded, color: _brandBlue), label: t('settings')),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- En-tête ----------
  Widget _buildHeader(TravelProvider travel, ColorScheme cs, String Function(String) t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${t('hello')}, ${travel.firstName ?? t('traveler')} 🌍',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface)),
            if (travel.userLocation != null) ...[
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.location_on_rounded, size: 14, color: _brandBlue),
                const SizedBox(width: 4),
                Text(travel.userLocation!, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              ]),
            ],
          ]),
        ),
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [_brandBlue, _brandNavy]),
            boxShadow: [BoxShadow(color: _brandBlue.withOpacity(0.4), blurRadius: 12)],
          ),
          child: Center(
            child: Text(
              (travel.firstName?.isNotEmpty == true) ? travel.firstName![0].toUpperCase() : 'V',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
        ),
      ]),
    );
  }

  // ---------- Carte bannière ----------
  Widget _buildHeroCard(String Function(String) t) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [_brandNavy, _brandBlue],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _brandBlue.withOpacity(0.4), blurRadius: 24, offset: const Offset(0, 12))],
      ),
      child: Stack(
        children: [
          Positioned(top: -15, right: -5, child: Icon(Icons.flight_takeoff_rounded, size: 55, color: Colors.white.withOpacity(0.15))),
          Positioned(bottom: -15, left: -10, child: Icon(Icons.explore_rounded, size: 45, color: Colors.white.withOpacity(0.12))),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.public_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 8),
              Expanded(child: Text(t('translateWorld'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25))),
            ]),
            const SizedBox(height: 10),
            Text(t('translateWorldDesc'), style: const TextStyle(fontSize: 13, color: Colors.white70)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => context.push('/scan'),
              icon: const Icon(Icons.document_scanner_rounded, size: 18),
              label: Text(t('scanNow')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: _brandBlue, elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  // ---------- Titre de section ----------
  Widget _sectionTitle(String title, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
    );
  }

  // ---------- Langues disponibles ----------
  Widget _buildLanguages(ColorScheme cs) {
    final langs = LanguageService.allLanguages.entries.toList();
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: langs.length,
        itemBuilder: (_, i) => Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Text(langs[i].value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: cs.onSurface)),
        ),
      ),
    );
  }

  // ---------- Statistiques ----------
  Widget _buildStats(TravelProvider travel, ColorScheme cs, String Function(String) t) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(children: [
        _StatItem(value: travel.scanHistory.length.toString(), label: t('translations'), icon: Icons.translate_rounded, color: _brandBlue, cs: cs),
        _divider(cs),
        _StatItem(value: travel.favorites.length.toString(), label: t('favorites'), icon: Icons.star_rounded, color: const Color(0xFFF59E0B), cs: cs),
        _divider(cs),
         _StatItem(value: '15', label: 'Languages', icon: Icons.public_rounded, color: _brandNavy, cs: cs),
      ]),
    );
  }

  Widget _divider(ColorScheme cs) => Container(width: 1, height: 40, color: cs.outlineVariant);
}

// ─────────── Widgets privés adaptatifs ───────────

class _StatItem extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  final ColorScheme cs;

  const _StatItem({required this.value, required this.label, required this.icon, required this.color, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cs.onSurface)),
        Text(label, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
      ]),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final Color color;
  final VoidCallback onTap;
  final ColorScheme cs;

  const _FeatureCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cs.outlineVariant),
          boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 24),
          ),
          const Spacer(),
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }
}