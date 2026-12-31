import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/catatan.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'mynotes.db';
  static const int _dbVersion = 1;
  static const String tableCatatan = 'catatan';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $tableCatatan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT NOT NULL,
            isi TEXT NOT NULL,
            dibuat_pada TEXT NOT NULL,
            diubah_pada TEXT
          )
        ''');
      },
    );
  }

  Future<List<Catatan>> getAllCatatan() async {
    final Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableCatatan,
      orderBy: 'dibuat_pada DESC, id DESC',
    );
    return maps.map(Catatan.fromMap).toList();
  }

  Future<Catatan?> getCatatanById(int id) async {
    final Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableCatatan,
      where: 'id = ?',
      whereArgs: <Object>[id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Catatan.fromMap(maps.first);
  }

  Future<int> insertCatatan(Catatan catatan) async {
    final Database db = await database;
    return db.insert(
      tableCatatan,
      catatan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateCatatan(Catatan catatan) async {
    final Database db = await database;
    return db.update(
      tableCatatan,
      catatan.toMap(),
      where: 'id = ?',
      whereArgs: <Object>[catatan.id!],
    );
  }

  Future<int> deleteCatatan(int id) async {
    final Database db = await database;
    return db.delete(
      tableCatatan,
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }
}
