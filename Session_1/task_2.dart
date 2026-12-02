
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Study Planner',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  // Internet Available
  bool internetAvailable = true;

  // Loading Status
  bool isLoading = false;

  // Show Tasks
  bool showTasks = false;

  // Hard-coded Tasks
  final List<String> _tasks = [
    'Maths - Trigonometry - 45 min',
    'Science - Physics - 30 min',
    'English - Grammar - 40 min',
    'Computer - Flutter - 60 min',
    'Gujarati - Literature - 30 min',
    'Maths - Algebra - 45 min',
  ];

  // Temporary Cached Tasks
  List<String> _cachedTasks = [];

  // Fetch Tasks Function
  Future<void> fetchTasks() async {

    // Internet OFF
    if (!internetAvailable) {
      setState(() {
        showTasks = _cachedTasks.isNotEmpty;
      });
      return;
    }

    // Start Loading
    setState(() {
      isLoading = true;
      showTasks = false;
    });

    // Wait 2 Seconds
    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) return;

    // Check Internet Again
    setState(() {
      isLoading = false;

      if (internetAvailable) {
        // Save Tasks in Cache
        _cachedTasks = List<String>.from(_tasks);
        showTasks = true;
      } else {
        showTasks = _cachedTasks.isNotEmpty;
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Study Planner',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [

            // Internet Switch
            SwitchListTile(
              title: const Text(
                'Internet available',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              value: internetAvailable,

              onChanged: (value) {
                setState(() {
                  internetAvailable = value;
                  showTasks = false;
                });
              },
            ),

            const SizedBox(height: 20),

            // Fetch Button
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: isLoading ? null : fetchTasks,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),

                child: const Text(
                  'Fetch my tasks',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Loading Indicator
            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            // Offline Banner
            if (showTasks && !internetAvailable)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 12),

                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(10),
                ),

                child: const Text(
                  'Offline: showing last copy',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            // No Internet Message
            if (!internetAvailable &&
                !showTasks &&
                !isLoading)
              const Center(
                child: Text(
                  'No internet and no saved data',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // Task List
            if (showTasks)
              Expanded(
                child: ListView.builder(

                  itemCount: _cachedTasks.length,

                  itemBuilder: (context, index) {

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(
                        bottom: 12,
                      ),

                      child: ListTile(

                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,

                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        title: Text(
                          _cachedTasks[index],
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
