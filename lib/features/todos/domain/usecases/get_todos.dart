import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

class GetTodos {
  const GetTodos(this._repository);

  final TodoRepository _repository;

  Future<List<Todo>> call() => _repository.getTodos();
}
