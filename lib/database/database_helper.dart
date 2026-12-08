import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const String databaseName = 'medsync.db';
  static const int databaseVersion = 1;

  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;
  final String? _customPath;

  DatabaseHelper._internal() : _customPath = null;

  DatabaseHelper.customPath(String path) : _customPath = path;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath;
    if (_customPath != null) {
      dbPath = _customPath;
    } else {
      final dirPath = await getDatabasesPath();
      dbPath = join(dirPath, databaseName);
    }

    return openDatabase(
      dbPath,
      version: databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        drug_category TEXT NOT NULL,
        category TEXT NOT NULL,
        usage_rule TEXT NOT NULL,
        dose REAL NOT NULL CHECK (dose > 0),
        stock REAL NOT NULL CHECK (stock >= 0),
        min_stock REAL NOT NULL CHECK (min_stock >= 0),
        expiry_date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER NOT NULL,
        time TEXT NOT NULL,
        reminder_enabled INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (medicine_id) REFERENCES medicines (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE consumption_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER NOT NULL,
        schedule_id INTEGER,
        log_type TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT '',
        amount REAL NOT NULL DEFAULT 0,
        log_date TEXT NOT NULL,
        log_time TEXT NOT NULL,
        FOREIGN KEY (medicine_id) REFERENCES medicines (id) ON DELETE CASCADE,
        FOREIGN KEY (schedule_id) REFERENCES schedules (id) ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_schedules_medicine ON schedules(medicine_id, time)',
    );
    await db.execute(
      'CREATE INDEX idx_logs_date ON consumption_logs(log_date, log_time)',
    );
    await db.execute(
      'CREATE INDEX idx_logs_schedule_date ON consumption_logs(schedule_id, log_date)',
    );
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _database = null;
  }
}
