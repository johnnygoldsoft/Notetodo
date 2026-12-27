import 'package:note_to_do/features/todos/domain/entities/todo.dart';
import 'package:note_to_do/features/todos/domain/repositories/todo_repository.dart';

class FakeTodoRepository implements TodoRepository {
  final List<Todo> todos = [];
  int _nextId = 1;

  @override
  Future<List<Todo>> getTodos() async => [...todos];

  @override
  Future<Todo> saveTodo(Todo todo) async {
    if (todo.id == null) {
      final saved = todo.copyWith(id: _nextId++);
      todos.add(saved);
      return saved;
    }
    final index = todos.indexWhere((existing) => existing.id == todo.id);
    if (index == -1) {
      throw StateError('Tâche introuvable');
    }
    todos[index] = todo;
    return todo;
  }

  @override
  Future<void> deleteTodo(int id) async {
    todos.removeWhere((todo) => todo.id == id);
  }
}
