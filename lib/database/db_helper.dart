import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'tasks.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            description TEXT,
            date TEXT,
            time TEXT,
            is_done INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  static Future<int> insertTask(Map<String, dynamic> data) async {
    final db = await database;
    return db.insert('tasks', data);
  }

  static Future<void> updateTask(int id, Map<String, dynamic> data) async {
    final db = await database;
    await db.update('tasks', data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> updateTaskStatus(int id, int status) async {
    final db = await database;
    await db.update(
      'tasks',
      {'is_done': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Map<String, dynamic>>> getTasksByDate(String date) async {
    final db = await database;
    return db.query('tasks', where: 'date = ?', whereArgs: [date]);
  }

  static Future<List<String>> getAllTaskDates() async {
    final db = await database;
    final res = await db.rawQuery('SELECT DISTINCT date FROM tasks');
    return res.map((e) => e['date'] as String).toList();
  }
}
