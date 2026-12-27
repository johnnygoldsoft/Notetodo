import 'package:note_to_do/core/notifications/reminder_scheduler.dart';

class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledTime,
  });

  final int id;
  final String title;
  final String body;
  final DateTime scheduledTime;
}

class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.scheduleError});

  final Object? scheduleError;
  final List<ScheduledReminder> scheduled = [];
  final List<int> cancelled = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    final error = scheduleError;
    if (error != null) throw error;
    scheduled.add(
      ScheduledReminder(
        id: id,
        title: title,
        body: body,
        scheduledTime: scheduledTime,
      ),
    );
  }

  @override
  Future<void> cancelReminder(int id) async {
    cancelled.add(id);
    scheduled.removeWhere((reminder) => reminder.id == id);
  }

  @override
  Future<void> cancelAllReminders() async {
    cancelled.addAll(scheduled.map((reminder) => reminder.id));
    scheduled.clear();
  }
}
