import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  String _targetLang = 'fr';
  Locale _appLocale = const Locale('fr');
  bool _notificationsEnabled = true;

  String get targetLang => _targetLang;
  Locale get appLocale => _appLocale;
  bool get notificationsEnabled => _notificationsEnabled;

  SettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _targetLang = prefs.getString('targetLang') ?? 'fr';
    final localeCode = prefs.getString('appLocale') ?? 'fr';
    _appLocale = Locale(localeCode);
    _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;

    // Sync avec NotificationService au démarrage
    NotificationService().setEnabled(_notificationsEnabled);

    notifyListeners();
  }

  Future<void> setTargetLang(String lang) async {
    _targetLang = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('targetLang', lang);
  }

  Future<void> setAppLocale(String code) async {
    _appLocale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('appLocale', code);
  }

  Future<void> toggleNotifications() async {
    _notificationsEnabled = !_notificationsEnabled;
    // Sync immédiat avec NotificationService
    NotificationService().setEnabled(_notificationsEnabled);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', _notificationsEnabled);
  }
}