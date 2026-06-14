import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' show openDatabase, Database;
import 'package:path/path.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static dynamic _database;
  DBHelper._init();

  Future<dynamic> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('daily_planner.db');
    return _database!;
  }

  Future<dynamic> _initDB(String fileName) async {
    if (kIsWeb) {
      return _WebDb();
    }
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL UNIQUE,
      password TEXT NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE tasks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      userId INTEGER NOT NULL,
      title TEXT NOT NULL,
      zone TEXT,
      priority TEXT,
      completed INTEGER DEFAULT 0,
      FOREIGN KEY(userId) REFERENCES users(id) ON DELETE CASCADE
    )
    ''');
  }

  Future close() async {
    final db = await instance.database;
    try {
      await db.close();
    } catch (_) {}
  }
}

class _WebDb {
  _WebDb();

  Future<int> insert(String table, Map<String, dynamic> values) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'db_$table';
    final s = prefs.getString(key);
    final list = s == null ? <dynamic>[] : jsonDecode(s) as List<dynamic>;

    if (table == 'users') {
      if (list.any((e) => e['username'] == values['username'])) {
        throw Exception('UNIQUE constraint failed: users.username');
      }
    }

    final nextId = list.isEmpty ? 1 : (list.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
    final map = Map<String, dynamic>.from(values);
    map['id'] = nextId;
    list.add(map);
    await prefs.setString(key, jsonEncode(list));
    return nextId;
  }

  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<dynamic>? whereArgs, String? orderBy}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'db_$table';
    final s = prefs.getString(key);
    final list = s == null ? <dynamic>[] : jsonDecode(s) as List<dynamic>;
    var maps = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();

    if (where != null && whereArgs != null && whereArgs.isNotEmpty) {
      final arg = whereArgs[0];
      if (where.contains('username')) {
        maps = maps.where((m) => (m['username']?.toString() ?? '') == arg.toString()).toList();
      } else if (where.contains('userId')) {
        maps = maps.where((m) {
          final v = m['userId'];
          return v == arg || v?.toString() == arg.toString();
        }).toList();
      } else if (where.contains('id')) {
        maps = maps.where((m) {
          final v = m['id'];
          return v == arg || v?.toString() == arg.toString();
        }).toList();
      }
    }
    return maps;
  }

  Future<int> update(String table, Map<String, dynamic> values, {String? where, List<dynamic>? whereArgs}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'db_$table';
    final s = prefs.getString(key);
    final list = s == null ? <dynamic>[] : jsonDecode(s) as List<dynamic>;
    var maps = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    int updated = 0;
    if (where != null && whereArgs != null && whereArgs.isNotEmpty) {
      final arg = whereArgs[0];
      for (var i = 0; i < maps.length; i++) {
        final v = maps[i]['id'];
        if (v == arg || v?.toString() == arg.toString()) {
          maps[i] = {...maps[i], ...values};
          updated++;
        }
      }
    }
    await prefs.setString(key, jsonEncode(maps));
    return updated;
  }

  Future<int> delete(String table, {String? where, List<dynamic>? whereArgs}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'db_$table';
    final s = prefs.getString(key);
    final list = s == null ? <dynamic>[] : jsonDecode(s) as List<dynamic>;
    var maps = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    int removed = 0;
    if (where != null && whereArgs != null && whereArgs.isNotEmpty) {
      final arg = whereArgs[0];
      maps.removeWhere((m) {
        final v = m['id'];
        final match = v == arg || v?.toString() == arg.toString();
        if (match) removed++;
        return match;
      });
    } else {
      removed = maps.length;
      maps = [];
    }
    await prefs.setString(key, jsonEncode(maps));
    return removed;
  }

  Future<void> close() async {}
}
