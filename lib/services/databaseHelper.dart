import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../models/note.dart';
import '../models/todo.dart';

/// Ancien point d'accès conservé temporairement pendant la migration vers
/// l'architecture par fonctionnalités.
@Deprecated('Utiliser les repositories des fonctionnalités notes/todos.')
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  final AppDatabase _appDatabase = AppDatabase();

  DatabaseHelper._internal();

  Future<Database> get database => _appDatabase.database;

  // Méthodes pour les tâches
  Future<int> insertTodo(Todo todo) async {
    final db = await database;
    final values = todo.toMap()..remove('id');
    return db.insert('todos', values);
  }

  Future<List<Todo>> getTodos() async {
    final db = await database;
    final maps = await db.query('todos');
    return List.generate(maps.length, (i) => Todo.fromMap(maps[i]));
  }

  Future<void> deleteTodo(int id) async {
    final db = await database;
    await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  // Méthodes pour les notes
  Future<int> insertNote(Note note) async {
    final db = await database;
    final values = note.toMap()..remove('id');
    return db.insert('notes', values);
  }

  Future<List<Note>> getNotes() async {
    final db = await database;
    final maps = await db.query('notes', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  Future<int> updateNote(Note note) async {
    final db = await database;
    return db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
