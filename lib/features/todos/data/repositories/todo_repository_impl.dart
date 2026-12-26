import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/todo_local_data_source.dart';
import '../models/todo_model.dart';

class TodoRepositoryImpl implements TodoRepository {
  const TodoRepositoryImpl(this._localDataSource);

  final TodoLocalDataSource _localDataSource;

  @override
  Future<List<Todo>> getTodos() async {
    final models = await _localDataSource.fetchTodos();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<Todo> saveTodo(Todo todo) async {
    final model = TodoModel.fromEntity(todo);
    final saved = todo.id == null
        ? await _localDataSource.insertTodo(model)
        : await _localDataSource.updateTodo(model);
    return saved.toEntity();
  }

  @override
  Future<void> deleteTodo(int id) => _localDataSource.deleteTodo(id);
}
