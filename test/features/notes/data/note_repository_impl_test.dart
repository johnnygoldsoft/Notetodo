import 'package:flutter_test/flutter_test.dart';
import 'package:note_to_do/core/database/app_database.dart';
import 'package:note_to_do/features/notes/data/datasources/note_local_data_source.dart';
import 'package:note_to_do/features/notes/data/repositories/note_repository_impl.dart';
import 'package:note_to_do/features/notes/domain/entities/note.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase appDatabase;
  late NoteRepositoryImpl repository;

  setUp(() {
    appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    repository = NoteRepositoryImpl(NoteLocalDataSource(appDatabase));
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test('insère, liste par date décroissante, modifie et supprime', () async {
    final first = await repository.saveNote(
      Note(
        title: 'Première',
        content: 'Contenu 1',
        createdAt: DateTime(2024, 1, 1),
      ),
    );
    final second = await repository.saveNote(
      Note(
        title: 'Deuxième',
        content: 'Contenu 2',
        createdAt: DateTime(2024, 1, 2),
      ),
    );

    expect(first.id, isNotNull);
    expect(second.id, isNotNull);
    expect(first.id, isNot(second.id));

    var notes = await repository.getNotes();
    expect(notes.map((note) => note.title), ['Deuxième', 'Première']);

    final updated = await repository.saveNote(
      first.copyWith(title: 'Première modifiée'),
    );
    expect(updated.title, 'Première modifiée');

    notes = await repository.getNotes();
    expect(notes, hasLength(2));
    expect(
      notes.firstWhere((note) => note.id == first.id).title,
      'Première modifiée',
    );

    await repository.deleteNote(first.id!);
    notes = await repository.getNotes();
    expect(notes.map((note) => note.title), ['Deuxième']);
  });
}
