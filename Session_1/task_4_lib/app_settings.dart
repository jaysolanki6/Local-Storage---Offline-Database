
import 'package:flutter/material.dart';

class AppSettings extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _loggedIn = false;

  bool get isDarkMode => _isDarkMode;
  bool get loggedIn => _loggedIn;

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  void toggleLogin() {
    _loggedIn = !_loggedIn;
    notifyListeners();
  }
}
