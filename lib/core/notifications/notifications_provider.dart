import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_reminder_scheduler.dart';
import 'reminder_scheduler.dart';

/// Fournit le planificateur de rappels utilisé par les cas d'utilisation.
final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return LocalReminderScheduler();
});
