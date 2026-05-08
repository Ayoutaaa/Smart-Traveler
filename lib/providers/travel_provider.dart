import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scan_result.dart';

class TravelProvider extends ChangeNotifier {
  String? _firstName;
  String? _lastName;
  String? _userLocation;
  double? _latitude;
  double? _longitude;
  List<ScanResult> _scanHistory = [];
  ScanResult? _lastScanResult;

  String? get firstName => _firstName;
  String? get lastName => _lastName;
  String? get userLocation => _userLocation;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  List<ScanResult> get scanHistory => List.unmodifiable(_scanHistory);
  List<ScanResult> get favorites =>
      _scanHistory.where((s) => s.isFavorite).toList();
  ScanResult? get lastScanResult => _lastScanResult;

  TravelProvider() {
    _load();
  }

  // ── Chargement complet au démarrage ──────────────────────
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _firstName    = prefs.getString('firstName');
    _lastName     = prefs.getString('lastName');
    _userLocation = prefs.getString('userLocation');
    _latitude     = prefs.getDouble('latitude');
    _longitude    = prefs.getDouble('longitude');

    // Charger l'historique persisté
    final raw = prefs.getStringList('scanHistory') ?? [];
    _scanHistory = raw.map((s) {
      try {
        return ScanResult.fromJson(jsonDecode(s) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }).whereType<ScanResult>().toList();

    notifyListeners();
  }

  // ── Sauvegarde de l'historique ────────────────────────────
  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _scanHistory
        .map((s) => jsonEncode(s.toJson()))
        .toList();
    await prefs.setStringList('scanHistory', list);
  }

  // ── Initialisation utilisateur ────────────────────────────
  Future<void> initializeUser({
    required String firstName,
    required String lastName,
    String? location,
    double? latitude,
    double? longitude,
  }) async {
    _firstName    = firstName;
    _lastName     = lastName;
    _userLocation = location;
    _latitude     = latitude;
    _longitude    = longitude;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('firstName', firstName);
    await prefs.setString('lastName', lastName);
    if (location  != null) await prefs.setString('userLocation', location);
    if (latitude  != null) await prefs.setDouble('latitude', latitude);
    if (longitude != null) await prefs.setDouble('longitude', longitude);

    notifyListeners();
  }

  // ── Last scan result (pour navigation vers /result) ───────
  void setLastScanResult(ScanResult? scan) {
    _lastScanResult = scan;
    notifyListeners();
  }

  // ── Historique ────────────────────────────────────────────
  Future<void> addScanToHistory(ScanResult result) async {
    _scanHistory.insert(0, result);
    notifyListeners();
    await _saveHistory();
  }

  Future<void> toggleFavorite(String id) async {
    final index = _scanHistory.indexWhere((s) => s.id == id);
    if (index != -1) {
      _scanHistory[index].isFavorite = !_scanHistory[index].isFavorite;
      notifyListeners();
      await _saveHistory();
    }
  }

  Future<void> clearHistory() async {
    _scanHistory.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('scanHistory');
  }

  // ── Déconnexion ───────────────────────────────────────────
  Future<void> logout() async {
    _firstName    = null;
    _lastName     = null;
    _userLocation = null;
    _latitude     = null;
    _longitude    = null;
    _scanHistory.clear();
    _lastScanResult = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}