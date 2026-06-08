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
  String category;
  DateTime? dueDate;

  Task(this.title, {this.done = false, this.category = 'Personal', this.dueDate});

  Map<String, Object?> toMap() => {
        'title': title,
        'done': done,
        'category': category,
        'dueDate': dueDate?.toIso8601String(),
      };

  factory Task.fromMap(Map<String, dynamic> map) {
    final due = map['dueDate'] as String?;
    return Task(
      map['title'] as String,
      done: map['done'] as bool? ?? false,
      category: map['category'] as String? ?? 'Personal',
      dueDate: due != null ? DateTime.tryParse(due) : null,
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

  static const List<String> categories = [
    'Study',
    'Work',
    'Shopping',
    'Personal',
  ];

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
  int get _overdueCount => _tasks.where((t) => !t.done && t.dueDate != null && t.dueDate!.isBefore(DateTime.now())).length;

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

  Future<void> _showTaskDialog({int? editIndex}) async {
    final isEdit = editIndex != null;
    final Task? existing = isEdit ? _tasks[editIndex] : null;

    final titleController = TextEditingController(text: existing?.title ?? _controller.text);
    String selectedCategory = existing?.category ?? categories.last;
    DateTime? selectedDate = existing?.dueDate;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Text(isEdit ? 'Edit Task' : 'Add Task'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'Task name'),
                  onSubmitted: (_) => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedCategory = v ?? categories.last),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(selectedDate == null ? 'No due date' : _formatDate(selectedDate!)),
                    ),
                    TextButton(
                      onPressed: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate ?? now,
                          firstDate: DateTime(now.year - 5),
                          lastDate: DateTime(now.year + 5),
                        );
                        if (picked != null) setState(() => selectedDate = picked);
                      },
                      child: const Text('Pick date'),
                    ),
                    if (selectedDate != null)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => selectedDate = null),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
              ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Save')),
            ],
          );
        });
      },
    );

    if (result != true) return;

    final text = titleController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      if (isEdit) {
        _tasks[editIndex] = Task(text, done: existing!.done, category: selectedCategory, dueDate: selectedDate);
      } else {
        _tasks.insert(0, Task(text, category: selectedCategory, dueDate: selectedDate));
        _controller.clear();
        _searchQuery = '';
        _searchController.clear();
      }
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
            Text('To-Do List'),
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
        onPressed: () => _showTaskDialog(),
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
                    _buildStatColumn('Overdue', _overdueCount, Colors.red),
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Quick add a new task',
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
                    onSubmitted: (_) => _showTaskDialog(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _showTaskDialog(),
                  child: const Text('Add'),
                ),
              ],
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
                        final isOverdue = !task.done && task.dueDate != null && task.dueDate!.isBefore(DateTime.now());
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          color: isOverdue ? Colors.red.shade50 : null,
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            onTap: () => _showTaskDialog(editIndex: actualIndex),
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
                              _buildSubtitle(task),
                              style: TextStyle(
                                color: task.done
                                    ? Colors.green
                                    : isOverdue
                                        ? Colors.red
                                        : Colors.orange,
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

  String _buildSubtitle(Task task) {
    final parts = <String>[];
    parts.add(task.category);
    if (task.dueDate != null) {
      final DateTime due = task.dueDate!;
      final now = DateTime.now();
      if (!task.done && due.isBefore(now)) {
        parts.add('Overdue ${_formatDate(due)}');
      } else if (!task.done) {
        final diff = due.difference(now).inDays;
        if (diff == 0) {
          parts.add('Due today');
        } else if (diff == 1) {
          parts.add('Due tomorrow');
        } else if (diff < 0) {
          parts.add('Overdue ${_formatDate(due)}');
        } else {
          parts.add('Due ${_formatDate(due)}');
        }
      } else {
        parts.add('Completed on ${_formatDate(due)}');
      }
    } else {
      parts.add(task.done ? 'Completed' : 'Pending');
    }
    return parts.join(' • ');
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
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
