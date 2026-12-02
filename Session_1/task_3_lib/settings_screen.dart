
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),

      body: ListTile(
        leading: const Icon(Icons.dark_mode),
        title: const Text('Dark mode'),
        subtitle: const Text('Enable dark theme'),
        trailing: Switch(
          value: settings.isDarkMode,
          onChanged: (value) {
            settings.toggleDarkMode(value);
          },
        ),
      ),
    );
  }
}
