import '../core/notifications/local_reminder_scheduler.dart';
import '../core/notifications/reminder_scheduler.dart';

/// Façade historique conservée le temps de migrer les écrans vers
/// [ReminderScheduler].
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  final ReminderScheduler _scheduler = LocalReminderScheduler();

  NotificationService._internal();

  Future<void> init() => _scheduler.initialize();

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? imagePath,
  }) async {
    try {
      await _scheduler.scheduleReminder(
        id: id,
        title: title,
        body: body,
        scheduledTime: scheduledTime,
      );
    } catch (error) {
      // Les anciens écrans ignorent encore l'échec de planification.
      // La nouvelle fonctionnalité Tâches remontera l'erreur à l'utilisateur.
      assert(() {
        // ignore: avoid_print
        print('Erreur lors de la programmation de la notification : $error');
        return true;
      }());
    }
  }

  Future<void> cancelNotification(int id) => _scheduler.cancelReminder(id);

  Future<void> cancelAllNotifications() => _scheduler.cancelAllReminders();
}
