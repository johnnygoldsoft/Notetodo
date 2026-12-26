import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Point d'accès unique à la base SQLite de l'application.
///
/// L'ouverture est mise en cache sous forme de [Future] pour éviter deux
/// ouvertures concurrentes de la même base.
class AppDatabase {
  AppDatabase({DatabaseFactory? factory, String? path})
      : _factory = factory,
        _customPath = path;

  static const int schemaVersion = 2;
  static const String defaultFileName = 'todo_database.db';

  final DatabaseFactory? _factory;
  final String? _customPath;

  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database {
    final db = _database;
    if (db != null && db.isOpen) {
      return Future.value(db);
    }
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    try {
      final factory = _factory ?? databaseFactory;
      final path = _customPath ??
          p.join(await factory.getDatabasesPath(), defaultFileName);
      final db = await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: schemaVersion,
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
        ),
      );
      _database = db;
      return db;
    } finally {
      _opening = null;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        reminder TEXT,
        completed INTEGER NOT NULL DEFAULT 0,
        notification_id INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE todos ADD COLUMN completed INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE todos ADD COLUMN notification_id INTEGER',
      );
    }
  }

  Future<void> close() async {
    final opening = _opening;
    final db = _database ?? (opening != null ? await opening : null);
    _database = null;
    _opening = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
