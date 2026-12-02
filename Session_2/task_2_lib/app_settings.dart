
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _loggedIn = false;

  final SharedPreferences prefs;

  AppSettings({
    required this.prefs,
    required bool initialDarkMode,
    required bool initialLoggedIn,
  }) {
    _isDarkMode = initialDarkMode;
    _loggedIn = initialLoggedIn;
  }

  bool get isDarkMode => _isDarkMode;
  bool get loggedIn => _loggedIn;

  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();

    await prefs.setBool('dark_mode', value);
  }

  Future<void> toggleLogin() async {
    _loggedIn = !_loggedIn;
    notifyListeners();

    await prefs.setBool('logged_in', _loggedIn);
  }
}
