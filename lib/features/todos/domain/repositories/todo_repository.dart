import '../entities/todo.dart';

/// Contrat de persistance des tâches.
abstract interface class TodoRepository {
  Future<List<Todo>> getTodos();

  /// Crée la tâche si [todo.id] est nul, sinon la met à jour.
  Future<Todo> saveTodo(Todo todo);

  Future<void> deleteTodo(int id);
}
