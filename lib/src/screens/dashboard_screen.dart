import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/sidebar.dart';
import '../widgets/heatmap.dart';
import '../widgets/badge_widget.dart';
import '../widgets/focus_zone.dart';
import '../widgets/activity_timeline.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';
import '../models/task.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _auth = AuthService();
  final _tasksSvc = TaskService();
  String username = '';
  int? userId;
  List<TaskModel> tasks = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final name = args != null && args['username'] != null ? args['username'] as String : '';
    if (username != name) {
      username = name;
      _loadUserAndTasks();
    }
  }

  Future<void> _loadUserAndTasks() async {
    if (username.isEmpty) return;
    final u = await _auth.getUserByUsername(username);
    if (u == null) return;
    userId = u.id;
    final list = await _tasksSvc.getTasksForUser(userId!);
    setState(() => tasks = list);
  }

  Future<void> _addOrEditTask({TaskModel? edit}) async {
    final titleCtrl = TextEditingController(text: edit?.title ?? '');
    String zone = edit?.zone ?? 'Work';
    String priority = edit?.priority ?? 'Medium';
    final res = await showDialog<bool>(context: context, builder: (c) {
      return AlertDialog(
        title: Text(edit == null ? 'Add Task' : 'Edit Task'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(value: zone, items: ['Learning', 'Work', 'Health', 'Personal'].map((z) => DropdownMenuItem(value: z, child: Text(z))).toList(), onChanged: (v) => zone = v ?? zone, decoration: const InputDecoration(labelText: 'Zone')),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(value: priority, items: ['High', 'Medium', 'Low'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(), onChanged: (v) => priority = v ?? priority, decoration: const InputDecoration(labelText: 'Priority')),
        ]),
        actions: [TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Save'))],
      );
    });
    if (res != true) return;
    final title = titleCtrl.text.trim();
    if (title.isEmpty || userId == null) return;
    if (edit == null) {
      final t = await _tasksSvc.createTask(TaskModel(userId: userId!, title: title, zone: zone, priority: priority));
      setState(() => tasks.insert(0, t));
    } else {
      final updated = TaskModel(id: edit.id, userId: edit.userId, title: title, zone: zone, priority: priority, completed: edit.completed);
      await _tasksSvc.updateTask(updated);
      await _loadUserAndTasks();
    }
  }

  Future<void> _toggleComplete(TaskModel t) async {
    final updated = TaskModel(id: t.id, userId: t.userId, title: t.title, zone: t.zone, priority: t.priority, completed: t.completed == 1 ? 0 : 1);
    await _tasksSvc.updateTask(updated);
    await _loadUserAndTasks();
  }

  Future<void> _deleteTask(TaskModel t) async {
    if (t.id != null) await _tasksSvc.deleteTask(t.id!);
    await _loadUserAndTasks();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 1000;
    return Scaffold(
      drawer: isWide ? null : const Drawer(child: SidebarNav()),
      floatingActionButton: FloatingActionButton(onPressed: () => _addOrEditTask(), child: const Icon(Icons.add)),
      body: SafeArea(
        child: Row(
          children: [
            if (isWide) const SizedBox(width: 260, child: SidebarNav()),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _buildHeader(context),
                  const SizedBox(height: 18),
                  Wrap(spacing: 18, runSpacing: 18, children: [_dailyCard(context), _goalsCard(context), _taskSummaryCard(context)]),
                  const SizedBox(height: 18),
                  _todaysTasks(context),
                  const SizedBox(height: 18),
                  _focusZones(),
                  const SizedBox(height: 18),
                  _heatmapAndBadges(),
                  const SizedBox(height: 18),
                  const SizedBox.shrink(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Welcome back, ${username.isEmpty ? 'Guest' : username}', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 4), Text('Here’s your daily plan', style: Theme.of(context).textTheme.bodyMedium)]),
        Row(children: [IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined)), CircleAvatar(child: Text(username.isNotEmpty ? username[0].toUpperCase() : '?'))])
      ],
    );
  }

  Widget _dailyCard(BuildContext context) {
    return SizedBox(
      width: 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Daily Planner', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(children: [
              CircleAvatar(radius: 36, backgroundColor: kPrimary, child: const Icon(Icons.show_chart, color: Colors.white, size: 32)),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('78', style: Theme.of(context).textTheme.headlineMedium), Text('Great focus today')])
            ])
          ]),
        ),
      ),
    );
  }

  Widget _goalsCard(BuildContext context) {
    return SizedBox(
      width: 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Weekly Goals', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('No goals yet')),
          ]),
        ),
      ),
    );
  }

  Widget _goalRow(goal) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(goal.title),
      const SizedBox(height: 6),
      LinearProgressIndicator(value: goal.progress, color: kPrimary, backgroundColor: kPrimary.withOpacity(0.2)),
    ]);
  }

  Widget _taskSummaryCard(BuildContext context) {
    return SizedBox(
      width: 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Task Summary', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _stat('Completed', tasks.where((t) => t.completed == 1).length, Colors.green),
              _stat('Pending', tasks.where((t) => t.completed == 0).length, kAccent),
              _stat('Overdue', 0, Colors.red),
            ])
          ]),
        ),
      ),
    );
  }

  Widget _stat(String label, int value, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text('$value', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))]);
  }

  Widget _focusZones() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Focus Zones'), const SizedBox(height: 12), Wrap(spacing: 12, children: const [FocusZoneWidget(zone: 'Learning'), FocusZoneWidget(zone: 'Work'), FocusZoneWidget(zone: 'Health'), FocusZoneWidget(zone: 'Personal')])]),
      ),
    );
  }

  Widget _todaysTasks(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("Today's Tasks", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            const Padding(padding: EdgeInsets.all(8.0), child: Text('No tasks available')),
          if (tasks.isNotEmpty)
            Column(
              children: tasks.map((t) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: Checkbox(value: t.completed == 1, onChanged: (_) => _toggleComplete(t)),
                      title: Text(t.title, style: Theme.of(context).textTheme.titleMedium),
                      subtitle: Row(children: [
                        Chip(label: Text(t.priority), visualDensity: VisualDensity.compact),
                        const SizedBox(width: 8),
                        Chip(label: Text(t.completed == 1 ? 'Completed' : 'Pending'), visualDensity: VisualDensity.compact)
                      ]),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(icon: const Icon(Icons.edit), onPressed: () => _addOrEditTask(edit: t)),
                        IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _deleteTask(t)),
                      ]),
                    ),
                  ),
                );
              }).toList(),
            ),
        ]),
      ),
    );
  }

  Widget _heatmapAndBadges() {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(18.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Productivity Heatmap'), const SizedBox(height: 12), const SizedBox(height: 200, child: HeatmapWidget())])))),
      const SizedBox(width: 18),
      SizedBox(width: 320, child: Card(child: Padding(padding: const EdgeInsets.all(18.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Achievements'), const SizedBox(height: 12), Row(children: const [BadgeWidget(name: 'Early Riser'), SizedBox(width: 8), BadgeWidget(name: 'Streak 7')])])))),
    ]);
  }
}
