import 'package:flutter_test/flutter_test.dart';
import 'package:note_to_do/features/notes/domain/entities/note.dart';
import 'package:note_to_do/features/notes/domain/note_validation_exception.dart';
import 'package:note_to_do/features/notes/domain/usecases/save_note.dart';

import '../../../fakes/fake_note_repository.dart';

void main() {
  late FakeNoteRepository repository;
  late SaveNote saveNote;

  setUp(() {
    repository = FakeNoteRepository();
    saveNote = SaveNote(repository);
  });

  test('refuse une note sans titre ni contenu', () async {
    await expectLater(
      saveNote(title: '   ', content: ''),
      throwsA(isA<NoteValidationException>()),
    );
    expect(repository.notes, isEmpty);
  });

  test('nettoie les espaces et déduit le titre du premier mot du contenu',
      () async {
    final saved = await saveNote(
      title: '   ',
      content: '  Bonjour   le monde  ',
    );

    expect(saved.title, 'Bonjour');
    expect(saved.content, 'Bonjour   le monde');
    expect(saved.id, isNotNull);
    expect(repository.notes, hasLength(1));
  });

  test('accepte une note avec un titre mais sans contenu', () async {
    final saved = await saveNote(title: 'Idées', content: '');

    expect(saved.title, 'Idées');
    expect(saved.content, isEmpty);
  });

  test('conserve la date de création lors d\'une modification', () async {
    final createdAt = DateTime(2024, 1, 15, 10, 30);
    final existing = await repository.saveNote(
      Note(
        title: 'Ancien titre',
        content: 'Ancien contenu',
        createdAt: createdAt,
      ),
    );

    final saved = await saveNote(
      existing: existing,
      title: 'Nouveau titre',
      content: 'Nouveau contenu',
    );

    expect(saved.id, existing.id);
    expect(saved.title, 'Nouveau titre');
    expect(saved.createdAt, createdAt);
    expect(repository.notes, hasLength(1));
    expect(repository.notes.single.content, 'Nouveau contenu');
  });
}
