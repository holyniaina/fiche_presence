import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._();

  DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(
      await getDatabasesPath(),
      'bible_study.db',
    );

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kids(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            age INTEGER,
            photo TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE attendance(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kidId INTEGER,
            date TEXT,
            present INTEGER,
            UNIQUE(kidId, date)
          )
        ''');
      },
    );
  }

  Future<void> saveAttendance(
      int kidId,
      String date,
      bool present,
      ) async {
    final db = await database;

    await db.insert(
      'attendance',
      {
        'kidId': kidId,
        'date': date,
        'present': present ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<bool> getAttendance(
      int kidId,
      String date,
      ) async {
    final db = await database;

    final result = await db.query(
      'attendance',
      where: 'kidId = ? AND date = ?',
      whereArgs: [kidId, date],
    );

    if (result.isEmpty) {
      return false;
    }

    return result.first['present'] == 1;
  }
}