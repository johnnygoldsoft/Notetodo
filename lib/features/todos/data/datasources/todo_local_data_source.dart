import '../../../../core/database/app_database.dart';
import '../models/todo_model.dart';

/// Accès SQLite dédié aux tâches.
class TodoLocalDataSource {
  const TodoLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<TodoModel>> fetchTodos() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'todos',
      orderBy: 'completed ASC, '
          'CASE WHEN reminder IS NULL THEN 1 ELSE 0 END ASC, '
          'reminder ASC, id DESC',
    );
    return rows.map(TodoModel.fromMap).toList(growable: false);
  }

  Future<TodoModel> insertTodo(TodoModel todo) async {
    final db = await _appDatabase.database;
    final values = todo.toMap()..remove('id');
    final id = await db.insert('todos', values);
    return todo.copyWith(id: id);
  }

  Future<TodoModel> updateTodo(TodoModel todo) async {
    final db = await _appDatabase.database;
    final id = todo.id;
    if (id == null) {
      throw ArgumentError('Impossible de modifier une tâche sans identifiant.');
    }
    final updated = await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated == 0) {
      throw StateError('Tâche introuvable (id: $id).');
    }
    return todo;
  }

  Future<void> deleteTodo(int id) async {
    final db = await _appDatabase.database;
    await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }
}
