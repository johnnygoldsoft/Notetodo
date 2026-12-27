import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:note_to_do/core/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'note_to_do_migration_',
    );
  });

  tearDown(() async {
    if (tempDirectory.existsSync()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('migre une base v1 vers v2 sans perdre les tâches existantes',
      () async {
    final databasePath = p.join(tempDirectory.path, 'legacy.db');
    final legacyDatabase = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE todos(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT,
              description TEXT,
              reminder TEXT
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
          await db.insert('todos', {
            'title': 'Ancienne tâche',
            'description': 'Description existante',
            'reminder': null,
          });
        },
      ),
    );
    await legacyDatabase.close();

    final appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: databasePath,
    );
    final db = await appDatabase.database;

    final columns = await db.rawQuery('PRAGMA table_info(todos)');
    final columnNames =
        columns.map((column) => column['name'] as String).toSet();
    expect(columnNames, containsAll({'completed', 'notification_id'}));

    final rows = await db.query('todos');
    expect(rows, hasLength(1));
    expect(rows.single['title'], 'Ancienne tâche');
    expect(rows.single['description'], 'Description existante');
    expect(rows.single['completed'], 0);
    expect(rows.single['notification_id'], isNull);

    await appDatabase.close();
  });
}
