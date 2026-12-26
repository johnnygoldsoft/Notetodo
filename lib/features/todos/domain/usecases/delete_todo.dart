import '../../../../core/notifications/reminder_scheduler.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

/// Supprime une tâche et annule le rappel qui lui est associé.
class DeleteTodo {
  const DeleteTodo(this._repository, this._scheduler);

  final TodoRepository _repository;
  final ReminderScheduler _scheduler;

  Future<void> call(Todo todo) async {
    final notificationId = todo.notificationId;
    if (notificationId != null) {
      await _scheduler.cancelReminder(notificationId);
    }
    final id = todo.id;
    if (id == null) return;
    await _repository.deleteTodo(id);
  }
}
