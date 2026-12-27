import 'package:flutter_test/flutter_test.dart';
import 'package:note_to_do/core/database/app_database.dart';
import 'package:note_to_do/features/todos/data/datasources/todo_local_data_source.dart';
import 'package:note_to_do/features/todos/data/repositories/todo_repository_impl.dart';
import 'package:note_to_do/features/todos/domain/entities/todo.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase appDatabase;
  late TodoRepositoryImpl repository;

  setUp(() {
    appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    repository = TodoRepositoryImpl(TodoLocalDataSource(appDatabase));
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test('persiste tous les champs et trie les tâches', () async {
    final now = DateTime.now();

    final noReminder = await repository.saveTodo(
      const Todo(title: 'Sans rappel', description: 'Desc'),
    );
    final farReminder = await repository.saveTodo(
      Todo(
        title: 'Rappel lointain',
        reminder: now.add(const Duration(days: 2)),
        notificationId: 42,
      ),
    );
    final nearReminder = await repository.saveTodo(
      Todo(
        title: 'Rappel proche',
        reminder: now.add(const Duration(days: 1)),
        notificationId: 43,
      ),
    );
    await repository.saveTodo(
      const Todo(title: 'Terminée', completed: true),
    );

    final todos = await repository.getTodos();
    expect(
      todos.map((todo) => todo.title),
      ['Rappel proche', 'Rappel lointain', 'Sans rappel', 'Terminée'],
    );

    final loaded = todos.firstWhere((todo) => todo.id == farReminder.id);
    expect(loaded.notificationId, 42);
    expect(loaded.reminder, farReminder.reminder);
    expect(loaded.completed, isFalse);

    final savedNear =
        todos.firstWhere((todo) => todo.id == nearReminder.id);
    expect(savedNear.notificationId, 43);

    final updated = await repository.saveTodo(
      farReminder.copyWith(completed: true, notificationId: null),
    );
    expect(updated.completed, isTrue);
    expect(updated.notificationId, isNull);

    await repository.deleteTodo(noReminder.id!);
    final remaining = await repository.getTodos();
    expect(remaining.any((todo) => todo.id == noReminder.id), isFalse);
    expect(remaining, hasLength(3));
  });
}
