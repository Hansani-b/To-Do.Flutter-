import 'db_helper.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user.dart';

class AuthService {
  final dbHelper = DBHelper.instance;

  Future<UserModel?> register(String username, String password) async {
    final db = await dbHelper.database;
    try {
      final id = await db.insert('users', {'username': username, 'password': password});
      return UserModel(id: id, username: username, password: password);
    } on DatabaseException catch (e) {
      // unique constraint fail
      return null;
    }
  }

  Future<UserModel?> login(String username, String password) async {
    final db = await dbHelper.database;
    final res = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (res.isEmpty) return null;
    final row = res.first;
    if (row['password'] == password) {
      return UserModel.fromMap(row);
    }
    return null;
  }

  Future<UserModel?> getUserByUsername(String username) async {
    final db = await dbHelper.database;
    final res = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }
}
