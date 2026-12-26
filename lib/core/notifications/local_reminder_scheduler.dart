import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_scheduler.dart';

/// Implémentation de [ReminderScheduler] basée sur
/// `flutter_local_notifications`.
class LocalReminderScheduler implements ReminderScheduler {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'reminders_channel',
    'Rappels',
    channelDescription: 'Rappels des tâches à effectuer',
    importance: Importance.max,
    priority: Priority.high,
  );

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: _androidDetails,
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
  );

  static bool _initialized = false;
  static Future<void>? _initializing;

  bool get _isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  @override
  Future<void> initialize() async {
    if (!_isSupported || _initialized) return;

    _initializing ??= _doInitialize();
    try {
      await _initializing;
    } finally {
      _initializing = null;
    }
  }

  Future<void> _doInitialize() async {
    tz_data.initializeTimeZones();

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        debugPrint('Notification sélectionnée : ${response.payload}');
      },
    );
    _initialized = true;
  }

  Future<bool> _ensurePermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return false;

      final notificationsGranted =
          await android.requestNotificationsPermission();
      if (notificationsGranted == false) return false;

      final canScheduleExact =
          await android.canScheduleExactNotifications() ?? true;
      if (!canScheduleExact) {
        final exactGranted = await android.requestExactAlarmsPermission();
        if (exactGranted != true) return false;
      }
      return true;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios == null) return false;
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    if (defaultTargetPlatform == TargetPlatform.macOS) {
      final macOS = _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      if (macOS == null) return false;
      return await macOS.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return false;
  }

  @override
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    if (!_isSupported) {
      throw const ReminderSchedulingException(
        'Les notifications ne sont pas prises en charge sur cette plateforme.',
      );
    }

    try {
      await initialize();
      final granted = await _ensurePermissions();
      if (!granted) {
        throw const ReminderPermissionException(
          'Autorisez les notifications et les alarmes exactes pour recevoir les rappels.',
        );
      }

      final timeZoneName = await FlutterTimezone.getLocalTimezone();
      final location = tz.getLocation(timeZoneName);
      final scheduledTz = tz.TZDateTime.from(scheduledTime, location);

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledTz,
        _notificationDetails,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'todo_$id',
      );
    } on ReminderPermissionException {
      rethrow;
    } on ReminderSchedulingException {
      rethrow;
    } catch (error) {
      throw ReminderSchedulingException(
        'Impossible de programmer le rappel ($error).',
      );
    }
  }

  @override
  Future<void> cancelReminder(int id) async {
    if (!_isSupported) return;
    await _plugin.cancel(id);
  }

  @override
  Future<void> cancelAllReminders() async {
    if (!_isSupported) return;
    await _plugin.cancelAll();
  }
}
