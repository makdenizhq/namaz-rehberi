import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String keyPreReminder = 'pre_reminder';
  static const String keyEzanMakam = 'ezan_makam';

  bool _preReminder = false;
  String _ezanMakam = 'Rast';

  bool get preReminder => _preReminder;
  String get ezanMakam => _ezanMakam;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _preReminder = prefs.getBool(keyPreReminder) ?? false;
    _ezanMakam = prefs.getString(keyEzanMakam) ?? 'Rast';
    notifyListeners();
  }

  Future<void> setPreReminder(bool value) async {
    _preReminder = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyPreReminder, value);
    notifyListeners();
  }

  Future<void> setEzanMakam(String value) async {
    _ezanMakam = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyEzanMakam, value);
    notifyListeners();
  }
}
