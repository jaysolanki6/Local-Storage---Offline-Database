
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

  bool internetAvailable = true;
  bool isLoading = false;
  bool showTasks = false;

  // Six Hard-coded Tasks
  final List<String> tasks = [
    'Maths - Trigonometry - 45 min',
    'Science - Physics - 30 min',
    'English - Grammar - 40 min',
    'Computer - Flutter - 60 min',
    'Gujarati - Literature - 30 min',
    'Maths - Algebra - 45 min',
  ];

  // Fetch Tasks Method
  Future<void> fetchTasks() async {

    if (!internetAvailable) {
      setState(() {
        showTasks = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      showTasks = false;
    });

    // Wait for 2 Seconds
    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
      showTasks = internetAvailable;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Planner'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            // Internet Switch
            SwitchListTile(
              title: const Text(
                'Internet available',
                style: TextStyle(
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

                child: const Text(
                  'Fetch my tasks',
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Loading Indicator
            if (isLoading)
              const CircularProgressIndicator(),

            // No Internet Message
            if (!internetAvailable)
              const Text(
                'No internet and no saved data',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),

            // Display Tasks
            if (showTasks)
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,

                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text('${index + 1}'),
                        ),

                        title: Text(tasks[index]),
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
