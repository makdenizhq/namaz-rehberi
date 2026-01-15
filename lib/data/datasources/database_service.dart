import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _database;
  static const String tableName = 'prayer_records';

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'smart_imam.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE prayer_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            prayer_name TEXT,
            timestamp TEXT,
            is_completed INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE user_scores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            score_type TEXT,
            points INTEGER,
            timestamp TEXT
          )
        ''');
      },
    );
  }

  static Future<void> logPrayer(String name, bool completed) async {
    final db = await database;
    await db.insert(
      tableName,
      {
        'prayer_name': name,
        'timestamp': DateTime.now().toIso8601String(),
        'is_completed': completed ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getPrayerRecords() async {
    final db = await database;
    return await db.query(tableName, orderBy: 'timestamp DESC');
  }

  static Future<Map<String, int>> getStats(Duration period) async {
    final db = await database;
    final now = DateTime.now();
    final startTime = now.subtract(period).toIso8601String();

    final result = await db.rawQuery('''
      SELECT prayer_name, COUNT(*) as count 
      FROM $tableName 
      WHERE timestamp >= ? AND is_completed = 1
      GROUP BY prayer_name
    ''', [startTime]);

    Map<String, int> stats = {};
    for (var row in result) {
      stats[row['prayer_name'] as String] = row['count'] as int;
    }
    return stats;
  }

  static Future<void> addScore(String type, int points) async {
    final db = await database;
    await db.insert('user_scores', {
      'score_type': type,
      'points': points,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  static Future<int> getTotalScore() async {
    final db = await database;
    final result = await db.rawQuery('SELECT SUM(points) as total FROM user_scores');
    return (result.first['total'] as int?) ?? 0;
  }
}
