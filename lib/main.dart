import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'core/notifications/local_reminder_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sqflite sur desktop.
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS)) {
    databaseFactory = databaseFactoryFfi;
  }

  try {
    await LocalReminderScheduler().initialize();
  } catch (error) {
    debugPrint('Initialisation des notifications impossible : $error');
  }

  runApp(const ProviderScope(child: NoteToDoApp()));
}
