import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:note_to_do/app.dart';
import 'package:note_to_do/core/notifications/notifications_provider.dart';
import 'package:note_to_do/features/notes/presentation/providers/notes_providers.dart';
import 'package:note_to_do/features/todos/presentation/providers/todos_providers.dart';

import 'fakes/fake_note_repository.dart';
import 'fakes/fake_reminder_scheduler.dart';
import 'fakes/fake_todo_repository.dart';

void main() {
  testWidgets('crée une note puis bascule vers l\'onglet des tâches',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final noteRepository = FakeNoteRepository();
    final todoRepository = FakeTodoRepository();
    final reminderScheduler = FakeReminderScheduler();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(noteRepository),
          todoRepositoryProvider.overrideWithValue(todoRepository),
          reminderSchedulerProvider.overrideWithValue(reminderScheduler),
        ],
        child: const NoteToDoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mes notes'), findsOneWidget);
    expect(find.textContaining('Aucune note'), findsOneWidget);

    await tester.tap(find.byTooltip('Nouvelle note'));
    await tester.pumpAndSettle();

    final contentField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == 'Écrivez votre note...',
    );
    expect(contentField, findsOneWidget);
    await tester.enterText(contentField, 'Texte de ma note');
    await tester.tap(find.byTooltip('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Texte'), findsOneWidget);
    expect(noteRepository.notes, hasLength(1));

    await tester.tap(find.text('Tâches'));
    await tester.pumpAndSettle();

    expect(find.text('Mes tâches'), findsOneWidget);
    expect(find.textContaining('Aucune tâche'), findsOneWidget);
  });
}
