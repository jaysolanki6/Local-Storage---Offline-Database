
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),

      body: Column(
        children: [
          ListTile(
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

          const Divider(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  settings.toggleLogin();
                },
                child: Text(
                  settings.loggedIn ? 'Log out' : 'Log in',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
