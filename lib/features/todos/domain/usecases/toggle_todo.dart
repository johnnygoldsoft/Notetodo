import '../entities/todo.dart';
import 'save_todo.dart';

/// Bascule l'état terminé / en cours d'une tâche.
class ToggleTodo {
  const ToggleTodo(this._saveTodo);

  final SaveTodo _saveTodo;

  Future<Todo> call(Todo todo) {
    return _saveTodo(
      existing: todo,
      title: todo.title,
      description: todo.description,
      reminder: todo.reminder,
      completed: !todo.completed,
    );
  }
}
