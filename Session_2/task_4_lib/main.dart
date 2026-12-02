
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';
import 'home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  final bool savedDarkMode =
      prefs.getBool('dark_mode') ?? false;

  final bool savedLogin =
      prefs.getBool('logged_in') ?? false;

  final String savedStudentName =
      prefs.getString('student_name') ?? '';

  runApp(
    ChangeNotifierProvider(
      create: (context) => AppSettings(
        prefs: prefs,
        initialDarkMode: savedDarkMode,
        initialLoggedIn: savedLogin,
        initialStudentName: savedStudentName,
      ),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,

          themeMode: settings.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,

          theme: ThemeData(
            brightness: Brightness.light,
            colorSchemeSeed: Colors.blue,
            useMaterial3: true,
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorSchemeSeed: Colors.blue,
            useMaterial3: true,
          ),

          home: const HomeScreen(),
        );
      },
    );
  }
}
