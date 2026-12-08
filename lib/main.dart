
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'new_task.dart';
import 'task.dart';
import 'database_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SimpleTaskApp());
}

class SimpleTaskApp extends StatelessWidget {
  const SimpleTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SimpleTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC2185B),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF5F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFC2185B),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        floatingActionButtonTheme:
            const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFC2185B),
          foregroundColor: Colors.white,
        ),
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
  List<Task> tasks = [];
  final dbHelper = DatabaseHelper.instance;

  StreamSubscription<AccelerometerEvent>?
      accelerometerSubscription;
    StreamSubscription<GyroscopeEvent>? gyroscopeSubscription;

    bool openingTask = false;
  bool earliestFirst = true;
  String sortLabel = 'Earliest deadline first';

    @override
    void initState() {
      super.initState();
      loadTasks();
      startAccelerometer();
      startGyroscope();
    }

  // Detect phone tilt and change the sorting order.
  void startAccelerometer() {
    accelerometerSubscription =
        accelerometerEventStream().listen((event) {
      if (!mounted) return;

      if (event.x < -5 && !earliestFirst) {
        setState(() {
          earliestFirst = true;
          sortLabel = 'Earliest deadline first';
          sortTasks();
        });
      } else if (event.x > 5 && earliestFirst) {
        setState(() {
          earliestFirst = false;
          sortLabel = 'Latest deadline first';
          sortTasks();
        });
      }
    });
  }
    void startGyroscope() {
    gyroscopeSubscription = gyroscopeEventStream().listen((event) async {
      debugPrint(
        'Gyroscope: X=${event.x}, Y=${event.y}, Z=${event.z}',
      );

      if (!mounted || openingTask) return;

      if (ModalRoute.of(context)?.isCurrent != true) return;

      if (event.x.abs() > 0.5 ||
          event.y.abs() > 0.5 ||
          event.z.abs() > 0.5) {
        openingTask = true;

        try {
          await addTask();
          await Future.delayed(const Duration(seconds: 2));
        } finally {
          openingTask = false;
        }
      }
    });
    }
  // Sort tasks by their deadlines.
  void sortTasks() {
    tasks.sort((a, b) {
      return earliestFirst
          ? a.deadline.compareTo(b.deadline)
          : b.deadline.compareTo(a.deadline);
    });
  }

    @override
    void dispose() {
      accelerometerSubscription?.cancel();
      gyroscopeSubscription?.cancel();
      super.dispose();
    }

  // Retrieve saved tasks from SQLite.
  Future<void> loadTasks() async {
    final savedTasks = await dbHelper.getTasks();

    if (!mounted) return;

    setState(() {
      tasks = savedTasks;
      sortTasks();
    });
  }

  // Create and save a new task.
  Future<void> addTask() async {
    final Task? task = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (context) => const NewTaskPage(),
      ),
    );

    if (task != null && mounted) {
      await dbHelper.insertTask(task);
      await loadTasks();
    }
  }

  // Open and edit an existing task.
  Future<void> editTask(Task task) async {
    final Task? updatedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (context) => NewTaskPage(
          existingTask: task,
        ),
      ),
    );

    if (updatedTask != null && mounted) {
      await dbHelper.updateTask(updatedTask);
      await loadTasks();
    }
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Display an image when there are no tasks.
  Widget buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/images.jpeg',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No tasks here.',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFFC2185B),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap + to create your first task.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // Confirm before deleting a task.
  Future<void> deleteTask(Task task) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: Text(
            'Are you sure you want to delete "${task.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC2185B),
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted && task.id != null) {
      await dbHelper.deleteTask(task.id!);
      await loadTasks();
    }
  }

  // Display all saved tasks.
  Widget buildTaskList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];

        return Card(
          color: task.color,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ListTile(
            onTap: () => editTask(task),
            onLongPress: () => deleteTask(task),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: const Icon(
              Icons.assignment_outlined,
              color: Color(0xFFC2185B),
            ),
            title: Text(
              task.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              'Deadline: ${formatDate(task.deadline)}',
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SimpleTask',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: tasks.isEmpty
          ? buildEmptyState()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    sortLabel,
                    style: const TextStyle(
                      color: Color(0xFFC2185B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: buildTaskList(),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: addTask,
        tooltip: 'New Task',
        child: const Icon(Icons.add),
      ),
    );
  }
}
