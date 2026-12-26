import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/notifications/notifications_provider.dart';
import '../../data/datasources/todo_local_data_source.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/delete_todo.dart';
import '../../domain/usecases/get_todos.dart';
import '../../domain/usecases/save_todo.dart';
import '../../domain/usecases/toggle_todo.dart';

final todoLocalDataSourceProvider = Provider<TodoLocalDataSource>((ref) {
  return TodoLocalDataSource(ref.watch(appDatabaseProvider));
});

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  return TodoRepositoryImpl(ref.watch(todoLocalDataSourceProvider));
});

final getTodosProvider = Provider<GetTodos>((ref) {
  return GetTodos(ref.watch(todoRepositoryProvider));
});

final saveTodoProvider = Provider<SaveTodo>((ref) {
  return SaveTodo(
    ref.watch(todoRepositoryProvider),
    ref.watch(reminderSchedulerProvider),
  );
});

final toggleTodoProvider = Provider<ToggleTodo>((ref) {
  return ToggleTodo(ref.watch(saveTodoProvider));
});

final deleteTodoProvider = Provider<DeleteTodo>((ref) {
  return DeleteTodo(
    ref.watch(todoRepositoryProvider),
    ref.watch(reminderSchedulerProvider),
  );
});

final todosProvider =
    AsyncNotifierProvider<TodosNotifier, List<Todo>>(TodosNotifier.new);

class TodosNotifier extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() => ref.watch(getTodosProvider)();

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(getTodosProvider)());
  }

  Future<Todo> save({
    Todo? existing,
    required String title,
    required String description,
    DateTime? reminder,
    bool? completed,
  }) async {
    final saved = await ref.read(saveTodoProvider)(
      existing: existing,
      title: title,
      description: description,
      reminder: reminder,
      completed: completed,
    );
    await reload();
    return saved;
  }

  Future<void> toggle(Todo todo) async {
    await ref.read(toggleTodoProvider)(todo);
    await reload();
  }

  Future<void> delete(Todo todo) async {
    await ref.read(deleteTodoProvider)(todo);
    await reload();
  }
}
