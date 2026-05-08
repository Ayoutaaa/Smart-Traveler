import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../providers/travel_provider.dart';
import '../providers/settings_provider.dart';
import '../services/app_translations.dart';

// Accents de marque
const _brandBlue = Color(0xFF2563EB);
const _brandNavy = Color(0xFF1E3A5F);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();

  String? _locationName;
  double? _lat, _lng;
  bool _locLoading = false, _saving = false;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _detectLocation() async {
    setState(() => _locLoading = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack('Activez la localisation dans les paramètres');
        setState(() => _locLoading = false);
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) {
          _showSnack('Permission de localisation refusée');
          setState(() => _locLoading = false);
          return;
        }
      }
      if (perm == LocationPermission.deniedForever) {
        _showSnack('Permission définitivement refusée');
        setState(() => _locLoading = false);
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
        timeLimit: const Duration(seconds: 15),
      );

      // Nominatim OpenStreetMap
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
            '?lat=${pos.latitude}&lon=${pos.longitude}'
            '&format=json&addressdetails=1&accept-language=fr',
      );

      final response = await http.get(url, headers: {
        'User-Agent': 'SmartTravelerApp/1.0',
      });

      String location;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data['address'] as Map<String, dynamic>;

        final suburb  = address['suburb']  as String?;
        final quarter = address['quarter'] as String?;
        final village = address['village'] as String?;
        final town    = address['town']    as String?;
        final city    = address['city']    as String?;
        final county  = address['county']  as String?;
        final state   = address['state']   as String?;
        final country = address['country'] as String?;

        final precise = suburb ?? quarter ?? village ?? town ?? city ?? county ?? state;
        final main = (precise != null && precise != city) ? city : null;

        final parts = <String>[
          if (precise != null) precise,
          if (main != null) main,
          if (country != null) country,
        ];

        location = parts.isNotEmpty
            ? parts.join(', ')
            : '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
      } else {
        location = '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
      }

      setState(() {
        _locationName = location;
        _lat = pos.latitude;
        _lng = pos.longitude;
        _locLoading = false;
      });
    } catch (e) {
      debugPrint('Location error: $e');
      setState(() => _locLoading = false);
      _showSnack('Impossible de détecter la localisation');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await context.read<TravelProvider>().initializeUser(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      location: _locationName,
      latitude: _lat,
      longitude: _lng,
    );
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = context.watch<SettingsProvider>().appLocale.languageCode;
    String t(String key) => AppTranslations.get(lang, key);

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                // Logo avec dégradé de marque
                Center(
                  child: Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [_brandNavy, _brandBlue]),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(
                        color: _brandBlue.withOpacity(0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )],
                    ),
                    child: const Icon(Icons.translate_rounded, size: 42, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 28),
                Center(child: Text(t('welcome'),
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: cs.onSurface))),
                const SizedBox(height: 6),
                Center(child: Text(t('welcomeDesc'),
                    style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant))),
                const SizedBox(height: 40),

                // Prénom
                Text(t('firstName'),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 8),
                _field(
                  controller: _firstNameCtrl,
                  hint: t('firstNameHint'),
                  icon: Icons.person_outline,
                  validator: (v) => (v == null || v.trim().isEmpty) ? t('required') : null,
                  cs: cs,
                ),
                const SizedBox(height: 20),

                // Nom
                Text(t('lastName'),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 8),
                _field(
                  controller: _lastNameCtrl,
                  hint: t('lastNameHint'),
                  icon: Icons.badge_outlined,
                  validator: (v) => (v == null || v.trim().isEmpty) ? t('required') : null,
                  cs: cs,
                ),
                const SizedBox(height: 28),

                // Localisation
                Text(t('location'),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: _brandBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.location_on_outlined, color: _brandBlue, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _locLoading
                          ? Row(children: [
                        SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: _brandBlue),
                        ),
                        const SizedBox(width: 10),
                        Text(t('detecting'), style: TextStyle(color: cs.onSurfaceVariant)),
                      ])
                          : Text(
                        _locationName ?? t('tapToDetect'),
                        style: TextStyle(
                          fontSize: 14,
                          color: _locationName != null ? cs.onSurface : cs.onSurfaceVariant,
                          fontWeight: _locationName != null ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _locLoading ? null : _detectLocation,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _locLoading ? _brandBlue.withOpacity(0.5) : _brandBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _locationName != null ? t('refresh') : t('detect'),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 40),

                // Bouton continuer
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _brandBlue,
                      disabledBackgroundColor: _brandBlue.withOpacity(0.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _saving
                        ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                        : Text(t('startAdventure'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    required ColorScheme cs,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: TextStyle(fontSize: 15, color: cs.onSurface),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: cs.onSurfaceVariant),
        prefixIcon: Icon(icon, color: _brandBlue, size: 20),
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _brandBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
        ),
      ),
    );
  }
}