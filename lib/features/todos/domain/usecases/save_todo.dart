import '../../../../core/notifications/reminder_scheduler.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';
import '../todo_validation_exception.dart';

/// Valide, enregistre une tâche et synchronise son rappel programmé.
///
/// Règles métier :
/// - le titre est obligatoire ;
/// - un nouveau rappel doit être dans le futur ;
/// - une tâche terminée n'a pas de notification active ;
/// - retirer le rappel ou supprimer la tâche annule la notification liée.
class SaveTodo {
  const SaveTodo(this._repository, this._scheduler);

  final TodoRepository _repository;
  final ReminderScheduler _scheduler;

  Future<Todo> call({
    Todo? existing,
    required String title,
    required String description,
    DateTime? reminder,
    bool? completed,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedDescription = description.trim();
    if (trimmedTitle.isEmpty) {
      throw const TodoValidationException('Le titre est obligatoire.');
    }

    final isCompleted = completed ?? existing?.completed ?? false;
    final reminderChanged = existing?.reminder != reminder;

    if (!isCompleted &&
        reminder != null &&
        reminderChanged &&
        !reminder.isAfter(DateTime.now())) {
      throw const TodoValidationException(
        'Choisissez une date et une heure futures pour le rappel.',
      );
    }

    int? notificationId;

    if (isCompleted) {
      final oldNotificationId = existing?.notificationId;
      if (oldNotificationId != null) {
        await _scheduler.cancelReminder(oldNotificationId);
      }
      notificationId = null;
    } else if (reminder != null && reminder.isAfter(DateTime.now())) {
      notificationId =
          existing?.notificationId ?? _generateNotificationId();
      final body = trimmedDescription.isNotEmpty
          ? trimmedDescription
          : 'C\'est l\'heure de terminer votre tâche !';
      await _scheduler.scheduleReminder(
        id: notificationId,
        title: 'Rappel : $trimmedTitle',
        body: body,
        scheduledTime: reminder,
      );
    } else {
      final oldNotificationId = existing?.notificationId;
      if (oldNotificationId != null) {
        await _scheduler.cancelReminder(oldNotificationId);
      }
      notificationId = null;
    }

    final todo = Todo(
      id: existing?.id,
      title: trimmedTitle,
      description: trimmedDescription,
      reminder: reminder,
      completed: isCompleted,
      notificationId: notificationId,
    );

    try {
      return await _repository.saveTodo(todo);
    } catch (_) {
      if (notificationId != null) {
        try {
          await _scheduler.cancelReminder(notificationId);
        } catch (_) {
          // On conserve l'erreur d'origine.
        }
      }
      rethrow;
    }
  }

  int _generateNotificationId() {
    return DateTime.now().microsecondsSinceEpoch & 0x7fffffff;
  }
}
