import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/travel_provider.dart';
import '../services/app_translations.dart';

// Couleurs de marque
const _brandBlue = Color(0xFF2563EB);
const _brandNavy = Color(0xFF1E3A5F);

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final travelP = context.watch<TravelProvider>();
    final lang = context.watch<SettingsProvider>().appLocale.languageCode;
    String t(String key) => AppTranslations.get(lang, key);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(t('settings'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
        leading: BackButton(color: cs.onSurface),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          _buildProfileCard(travelP, cs, t),
          const SizedBox(height: 24),

          _SectionHeader(title: t('appearance'), cs: cs),
          const SizedBox(height: 12),
          _SettingsCard(cs: cs, children: [
            Consumer<ThemeProvider>(
              builder: (context, themeP, _) => _SwitchTile(
                icon: Icons.dark_mode_rounded,
                iconColor: const Color(0xFF7C3AED),
                title: t('darkMode'),
                subtitle: t('darkModeDesc'),
                value: themeP.mode == ThemeMode.dark,
                onChanged: (_) => themeP.toggleTheme(),
                cs: cs,
              ),
            ),
            Divider(height: 1, indent: 56, color: cs.outlineVariant),
            Consumer<SettingsProvider>(
              builder: (context, settingsP, _) => _SwitchTile(
                icon: Icons.notifications_rounded,
                iconColor: const Color(0xFFF59E0B),
                title: t('notifications'),
                subtitle: t('notificationsDesc'),
                value: settingsP.notificationsEnabled,
                onChanged: (_) => settingsP.toggleNotifications(),
                cs: cs,
              ),
            ),
          ]),
          const SizedBox(height: 24),

          _SectionHeader(title: t('translation'), cs: cs),
          const SizedBox(height: 12),
          Consumer<SettingsProvider>(
            builder: (context, settingsP, _) =>
                _buildLanguageCard(context, settingsP, cs, t),
          ),
          const SizedBox(height: 24),

          _SectionHeader(title: t('application'), cs: cs),
          const SizedBox(height: 12),
          _SettingsCard(cs: cs, children: [
            _ListTile(
              icon: Icons.info_outline_rounded,
              iconColor: _brandBlue,                 // accent de marque
              title: t('about'),
              subtitle: t('aboutDesc'),
              onTap: () => context.push('/about'),
              cs: cs,
            ),
          ]),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _confirmLogout(context, travelP, cs, t),
              icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
              label: Text(t('logout'), style: const TextStyle(color: Color(0xFFEF4444))),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFFEF4444)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(t('version'), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _buildProfileCard(TravelProvider travel, ColorScheme cs, String Function(String) t) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_brandBlue, _brandNavy]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        Container(
          width: 54, height: 54,
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16)),
          child: Center(
            child: Text(
              (travel.firstName?.isNotEmpty == true) ? travel.firstName![0].toUpperCase() : 'V',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${travel.firstName ?? ''} ${travel.lastName ?? ''}'.trim(),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            if (travel.userLocation != null) ...[
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.location_on_rounded, size: 13, color: Colors.white70),
                const SizedBox(width: 4),
                Text(travel.userLocation!, style: const TextStyle(fontSize: 13, color: Colors.white70)),
              ]),
            ],
          ]),
        ),
        Text('${travel.scanHistory.length}\n${t('scans')}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _buildLanguageCard(BuildContext context, SettingsProvider settingsP,
      ColorScheme cs, String Function(String) t) {
    const appLanguages = {'fr': 'Français', 'en': 'English', 'ar': 'العربية'};

    return _SettingsCard(cs: cs, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                  color: _brandBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.language_rounded, color: _brandBlue, size: 18),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('appLang'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
              Text(t('appLangDesc'),
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: cs.outlineVariant),
              borderRadius: BorderRadius.circular(10),
              color: cs.surface,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: settingsP.appLocale.languageCode,
                isExpanded: true,
                dropdownColor: cs.surfaceContainerHighest,
                style: TextStyle(color: cs.onSurface, fontSize: 14),
                items: appLanguages.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    settingsP.setAppLocale(v);
                    settingsP.setTargetLang(v);
                  }
                },
              ),
            ),
          ),
        ]),
      ),
    ]);
  }

  void _confirmLogout(BuildContext context, TravelProvider travel,
      ColorScheme cs, String Function(String) t) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(t('logoutTitle')),
        content: Text(t('logoutConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('cancel'))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              travel.logout().then((_) { if (ctx.mounted) context.go('/login'); });
            },
            child: Text(t('confirm'), style: const TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
  }
}

// ── Widgets utilitaires ───────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final ColorScheme cs;
  const _SectionHeader({required this.title, required this.cs});
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Text(title,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
            color: cs.onSurfaceVariant, letterSpacing: 0.5)),
  );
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

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final ColorScheme cs;
  const _SwitchTile({required this.icon, required this.iconColor,
    required this.title, required this.subtitle,
    required this.value, required this.onChanged, required this.cs});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: iconColor, size: 18),
    ),
    title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
    subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
    trailing: Switch(value: value, onChanged: onChanged),
  );
}

class _ListTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final VoidCallback onTap;
  final ColorScheme cs;
  const _ListTile({required this.icon, required this.iconColor,
    required this.title, required this.subtitle,
    required this.onTap, required this.cs});
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: iconColor, size: 18),
    ),
    title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
    subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
    trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
  );
}