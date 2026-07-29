import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scan_history.dart';

class ScanProvider with ChangeNotifier {
  List<ScanHistory> _scanHistory = [];
  String _currentLanguage = 'en';
  bool _hasSelectedLanguage = false;
  late final Future<void> initialization;

  List<ScanHistory> get scanHistory => List.unmodifiable(_scanHistory);
  String get currentLanguage => _currentLanguage;
  bool get hasSelectedLanguage => _hasSelectedLanguage;

  ScanProvider() {
    initialization = _initialize();
  }

  Future<void> _initialize() async {
    await Future.wait([
      _loadHistory(),
      _loadLanguageSelection(),
    ]);
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyJson = prefs.getString('scanHistory');
    if (historyJson != null) {
      final List<dynamic> decoded = json.decode(historyJson);
      _scanHistory = decoded.map((item) => ScanHistory.fromJson(item)).toList();
      notifyListeners();
    }
  }

  Future<void> _loadLanguageSelection() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('appLanguage') ?? 'en';
    _hasSelectedLanguage = prefs.getBool('hasSelectedLanguage') ?? false;
    notifyListeners();
  }

  Future<void> addScan(ScanHistory scan) async {
    _scanHistory.insert(0, scan);
    await _saveHistory();
    notifyListeners();
  }

  Future<void> deleteScan(String id) async {
    _scanHistory.removeWhere((scan) => scan.id == id);
    await _saveHistory();
    notifyListeners();
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(_scanHistory.map((s) => s.toJson()).toList());
    await prefs.setString('scanHistory', encoded);
  }

  Future<void> setLanguage(String languageCode) async {
    _currentLanguage = languageCode;
    _hasSelectedLanguage = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('appLanguage', languageCode);
    await prefs.setBool('hasSelectedLanguage', true);
    notifyListeners();
  }
}
