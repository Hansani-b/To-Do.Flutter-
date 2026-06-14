import 'db_helper.dart';
import '../models/task.dart';

class TaskService {
  final dbHelper = DBHelper.instance;

  Future<List<TaskModel>> getTasksForUser(int userId) async {
    final db = await dbHelper.database;
    final res = await db.query('tasks', where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
    try {
      // debug: log raw rows to help diagnose missing tasks on web
      // ignore: avoid_print
      print('TaskService.getTasksForUser raw rows: $res');
    } catch (_) {}
    final List<TaskModel> list = [];
    for (final item in (res as List)) {
      final Map<String, dynamic> m = Map<String, dynamic>.from(item as Map);
      list.add(TaskModel.fromMap(m));
    }
    return list;
  }

  Future<TaskModel> createTask(TaskModel t) async {
    final db = await dbHelper.database;
    final id = await db.insert('tasks', t.toMap());
    return TaskModel(id: id, userId: t.userId, title: t.title, zone: t.zone, priority: t.priority, completed: t.completed);
  }

  Future<int> updateTask(TaskModel t) async {
    final db = await dbHelper.database;
    return await db.update('tasks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> deleteTask(int id) async {
    final db = await dbHelper.database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
