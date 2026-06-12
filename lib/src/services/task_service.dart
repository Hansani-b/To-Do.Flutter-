import 'db_helper.dart';
import 'package:sqflite/sqflite.dart';
import '../models/task.dart';

class TaskService {
  final dbHelper = DBHelper.instance;

  Future<List<TaskModel>> getTasksForUser(int userId) async {
    final db = await dbHelper.database;
    final res = await db.query('tasks', where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
    return res.map((r) => TaskModel.fromMap(r)).toList();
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
