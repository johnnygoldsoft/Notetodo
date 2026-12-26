/// Contrat d'accès à la planification des rappels.
///
/// L'abstraction permet au domaine de dépendre uniquement d'une interface,
/// sans connaître `flutter_local_notifications`.
abstract interface class ReminderScheduler {
  Future<void> initialize();

  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  });

  Future<void> cancelReminder(int id);

  Future<void> cancelAllReminders();
}

/// L'utilisateur a refusé la permission d'envoyer des notifications ou
/// d'utiliser les alarmes exactes.
class ReminderPermissionException implements Exception {
  const ReminderPermissionException(this.message);

  final String message;

  @override
  String toString() => 'ReminderPermissionException: $message';
}

/// Une erreur technique a empêché la programmation d'un rappel.
class ReminderSchedulingException implements Exception {
  const ReminderSchedulingException(this.message);

  final String message;

  @override
  String toString() => 'ReminderSchedulingException: $message';
}
