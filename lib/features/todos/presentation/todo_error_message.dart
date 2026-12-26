import '../../../core/notifications/reminder_scheduler.dart';
import '../domain/todo_validation_exception.dart';

/// Traduit une erreur de la fonctionnalité Tâches en message lisible.
String todoErrorMessage(Object error) {
  if (error is TodoValidationException) return error.message;
  if (error is ReminderPermissionException) return error.message;
  if (error is ReminderSchedulingException) return error.message;
  return 'Une erreur est survenue. Réessayez.';
}
