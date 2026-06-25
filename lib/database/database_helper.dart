import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'diary.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE diaries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            content TEXT,
            date TEXT
          )
        ''');
      },
    );
  }

  static Future<int> insertDiary(Map<String, dynamic> data) async {
    final dbClient = await db;
    return dbClient.insert('diaries', data);
  }

  static Future<List<Map<String, dynamic>>> getDiaries() async {
    final dbClient = await db;
    return dbClient.query('diaries', orderBy: 'id DESC');
  }

  static Future<List<Map<String, dynamic>>> searchDiary(String key) async {
    final dbClient = await db;
    return dbClient.query(
      'diaries',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$key%', '%$key%'],
    );
  }
}