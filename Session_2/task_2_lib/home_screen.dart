
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_settings.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _internetAvailable = true;
  bool _isLoading = false;

  List<String> _tasks = [];

  // Temporary cache (resets after app restart)
  List<String> _cachedTasks = [];

  String _message = '';
  bool _showOfflineBanner = false;

  Future<void> fetchTasks() async {
    if (!_internetAvailable) {
      setState(() {
        _isLoading = false;

        if (_cachedTasks.isNotEmpty) {
          _tasks = List.from(_cachedTasks);
          _showOfflineBanner = true;
          _message = '';
        } else {
          _tasks = [];
          _showOfflineBanner = false;
          _message = 'No internet and no saved data';
        }
      });

      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
      _showOfflineBanner = false;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _tasks = [
        'Maths',
        'Science',
        'English',
        'Computer',
        'Gujarati',
        'Maths Revision',
      ];

      _cachedTasks = List.from(_tasks);

      _isLoading = false;
      _showOfflineBanner = false;
      _message = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              title: const Text('Internet available'),
              value: _internetAvailable,
              onChanged: (value) {
                setState(() {
                  _internetAvailable = value;
                });
              },
            ),

            const SizedBox(height: 20),

            // Login status check
            if (!settings.loggedIn)
              const Center(
                child: Text(
                  'Please log in',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else
              ElevatedButton(
                onPressed: _isLoading ? null : fetchTasks,
                child: const Text('Fetch my tasks'),
              ),

            const SizedBox(height: 20),

            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            // Offline banner
            if (_showOfflineBanner)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Colors.orange,
                child: const Text(
                  'Offline: showing last copy',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            if (_message.isNotEmpty)
              Center(
                child: Text(
                  _message,
                  style: const TextStyle(fontSize: 16),
                ),
              ),

            const SizedBox(height: 10),

            // Tasks list
            Expanded(
              child: ListView.builder(
                itemCount: _tasks.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.task_alt,
                        color: Colors.green,
                      ),
                      title: Text(_tasks[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
