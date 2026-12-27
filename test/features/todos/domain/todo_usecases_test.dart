import 'package:flutter_test/flutter_test.dart';
import 'package:note_to_do/core/notifications/reminder_scheduler.dart';
import 'package:note_to_do/features/todos/domain/todo_validation_exception.dart';
import 'package:note_to_do/features/todos/domain/usecases/delete_todo.dart';
import 'package:note_to_do/features/todos/domain/usecases/save_todo.dart';
import 'package:note_to_do/features/todos/domain/usecases/toggle_todo.dart';

import '../../../fakes/fake_reminder_scheduler.dart';
import '../../../fakes/fake_todo_repository.dart';

void main() {
  late FakeTodoRepository repository;
  late FakeReminderScheduler scheduler;
  late SaveTodo saveTodo;

  DateTime futureDate() => DateTime.now().add(const Duration(days: 1));

  setUp(() {
    repository = FakeTodoRepository();
    scheduler = FakeReminderScheduler();
    saveTodo = SaveTodo(repository, scheduler);
  });

  test('refuse une tâche sans titre', () async {
    await expectLater(
      saveTodo(title: '   ', description: 'desc'),
      throwsA(isA<TodoValidationException>()),
    );
    expect(repository.todos, isEmpty);
  });

  test('refuse un rappel dans le passé pour une nouvelle tâche', () async {
    final past = DateTime.now().subtract(const Duration(minutes: 1));

    await expectLater(
      saveTodo(title: 'Tâche', description: '', reminder: past),
      throwsA(isA<TodoValidationException>()),
    );
    expect(scheduler.scheduled, isEmpty);
    expect(repository.todos, isEmpty);
  });

  test('programme un rappel futur et enregistre son identifiant', () async {
    final reminder = futureDate();
    final saved = await saveTodo(
      title: '  Appeler le médecin  ',
      description: '',
      reminder: reminder,
    );

    expect(saved.title, 'Appeler le médecin');
    expect(saved.reminder, reminder);
    expect(saved.notificationId, isNotNull);
    expect(saved.id, isNotNull);
    expect(repository.todos.single, saved);

    expect(scheduler.scheduled, hasLength(1));
    final scheduled = scheduler.scheduled.single;
    expect(scheduled.id, saved.notificationId);
    expect(scheduled.title, 'Rappel : Appeler le médecin');
    expect(scheduled.body, 'C\'est l\'heure de terminer votre tâche !');
    expect(scheduled.scheduledTime, reminder);
  });

  test('annule le rappel quand la tâche est terminée', () async {
    final saved = await saveTodo(
      title: 'Tâche',
      description: 'Description',
      reminder: futureDate(),
    );
    final toggleTodo = ToggleTodo(saveTodo);

    final completed = await toggleTodo(saved);

    expect(completed.completed, isTrue);
    expect(completed.notificationId, isNull);
    expect(scheduler.cancelled, contains(saved.notificationId));
    expect(scheduler.scheduled, isEmpty);
    expect(repository.todos.single.completed, isTrue);

    final reopened = await toggleTodo(completed);
    expect(reopened.completed, isFalse);
    expect(reopened.notificationId, isNotNull);
    expect(scheduler.scheduled, hasLength(1));
  });

  test('annule l\'ancien rappel quand on retire la date', () async {
    final saved = await saveTodo(
      title: 'Tâche',
      description: '',
      reminder: futureDate(),
    );

    final withoutReminder = await saveTodo(
      existing: saved,
      title: saved.title,
      description: saved.description,
      reminder: null,
    );

    expect(withoutReminder.reminder, isNull);
    expect(withoutReminder.notificationId, isNull);
    expect(scheduler.cancelled, contains(saved.notificationId));
    expect(scheduler.scheduled, isEmpty);
  });

  test('n\'enregistre rien si la planification échoue', () async {
    final failingScheduler = FakeReminderScheduler(
      scheduleError: const ReminderPermissionException('Permission refusée'),
    );
    final useCase = SaveTodo(repository, failingScheduler);

    await expectLater(
      useCase(title: 'Tâche', description: '', reminder: futureDate()),
      throwsA(isA<ReminderPermissionException>()),
    );
    expect(repository.todos, isEmpty);
  });

  test('supprime la tâche et annule sa notification', () async {
    final saved = await saveTodo(
      title: 'À supprimer',
      description: '',
      reminder: futureDate(),
    );
    final deleteTodo = DeleteTodo(repository, scheduler);

    await deleteTodo(saved);

    expect(repository.todos, isEmpty);
    expect(scheduler.cancelled, contains(saved.notificationId));
    expect(scheduler.scheduled, isEmpty);
  });
}
