import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TodoPage(),
    );
  }
}

class Task {
  String title;
  bool done;

  Task(this.title, {this.done = false});

  Map<String, Object> toMap() => {
        'title': title,
        'done': done,
      };

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      map['title'] as String,
      done: map['done'] as bool? ?? false,
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<Task> _tasks = [];
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  static const _prefsKey = 'todo_tasks';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  List<Task> get _filteredTasks {
    if (_searchQuery.isEmpty) return _tasks;
    final lower = _searchQuery.toLowerCase();
    return _tasks.where((task) => task.title.toLowerCase().contains(lower)).toList();
  }

  int get _completedCount => _tasks.where((task) => task.done).length;
  int get _pendingCount => _tasks.length - _completedCount;

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return;

    final list = jsonDecode(raw) as List<dynamic>;
    setState(() {
      _tasks
        ..clear()
        ..addAll(list
            .whereType<Map<String, dynamic>>()
            .map(Task.fromMap)
            .toList());
    });
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_tasks.map((task) => task.toMap()).toList());
    await prefs.setString(_prefsKey, raw);
  }

  void _addTask() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task name.')),
      );
      return;
    }
    setState(() {
      _tasks.insert(0, Task(text));
      _controller.clear();
      _searchQuery = '';
      _searchController.clear();
    });
    _saveTasks();
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasks();
  }

  void _toggleDone(int index, bool? value) {
    setState(() {
      _tasks[index].done = value ?? false;
    });
    _saveTasks();
  }

  Future<void> _editTask(int index) async {
    final task = _filteredTasks[index];
    final originalText = task.title;
    final controller = TextEditingController(text: originalText);
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Task'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Task name'),
            onSubmitted: (_) => Navigator.of(context).pop(controller.text.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result == null || result.isEmpty) return;

    final taskIndex = _tasks.indexWhere((item) => item.title == originalText && item.done == task.done);
    if (taskIndex == -1) return;

    setState(() {
      _tasks[taskIndex].title = result;
    });
    _saveTasks();
  }

  void _updateSearchQuery(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.task_alt_rounded, size: 28),
            SizedBox(width: 12),
            Text('Namer To-Do'),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Text(
              'Quickly add, edit, search, and complete tasks',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary.withAlpha((0.9 * 255).round()),
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatColumn('Total', _tasks.length, Colors.blue),
                    _buildStatColumn('Completed', _completedCount, Colors.green),
                    _buildStatColumn('Pending', _pendingCount, Colors.orange),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: _updateSearchQuery,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search tasks',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Add a new task',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                  },
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onSubmitted: (_) => _addTask(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _filteredTasks.isEmpty
                  ? Center(
                      child: Text(
                        _tasks.isEmpty ? 'No tasks yet' : 'No tasks match your search',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = _filteredTasks[index];
                        final actualIndex = _tasks.indexOf(task);
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            onTap: () => _editTask(index),
                            leading: Checkbox(
                              value: task.done,
                              onChanged: (v) => _toggleDone(actualIndex, v),
                            ),
                            title: Text(
                              task.title,
                              style: task.done
                                  ? const TextStyle(
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.grey,
                                    )
                                  : const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              task.done ? 'Completed' : 'Pending',
                              style: TextStyle(
                                color: task.done ? Colors.green : Colors.orange,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _deleteTask(actualIndex),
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

  Widget _buildStatColumn(String label, int value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
              color: color.withAlpha((0.9 * 255).round()),
              fontWeight: FontWeight.bold,
            )),
        const SizedBox(height: 8),
        Text('$value', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
