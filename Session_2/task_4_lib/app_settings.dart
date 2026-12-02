
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _loggedIn = false;
  String _studentName = '';

  final SharedPreferences prefs;

  AppSettings({
    required this.prefs,
    required bool initialDarkMode,
    required bool initialLoggedIn,
    required String initialStudentName,
  }) {
    _isDarkMode = initialDarkMode;
    _loggedIn = initialLoggedIn;
    _studentName = initialStudentName;
  }

  bool get isDarkMode => _isDarkMode;
  bool get loggedIn => _loggedIn;
  String get studentName => _studentName;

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

  Future<void> saveStudentName(String name) async {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      return;
    }

    await prefs.setString('student_name', trimmedName);

    _studentName = trimmedName;
    notifyListeners();
  }

  // Reset all preferences
  Future<void> resetPreferences() async {
    await prefs.remove('dark_mode');
    await prefs.remove('logged_in');
    await prefs.remove('student_name');

    _isDarkMode = false;
    _loggedIn = false;
    _studentName = '';

    notifyListeners();
  }
}
