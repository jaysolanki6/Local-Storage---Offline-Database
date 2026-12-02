
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _loggedIn = false;

  bool get isDarkMode => _isDarkMode;
  bool get loggedIn => _loggedIn;

  AppSettings({bool initialDarkMode = false}) {
    _isDarkMode = initialDarkMode;
  }

  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);

    notifyListeners();
  }

  void toggleLogin() {
    _loggedIn = !_loggedIn;
    notifyListeners();
  }
}
