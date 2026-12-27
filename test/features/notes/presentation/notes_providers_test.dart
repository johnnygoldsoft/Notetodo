import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:note_to_do/features/notes/domain/note_validation_exception.dart';
import 'package:note_to_do/features/notes/presentation/providers/notes_providers.dart';

import '../../../fakes/fake_note_repository.dart';

void main() {
  test('NotesNotifier sauvegarde puis la recherche filtre les notes',
      () async {
    final repository = FakeNoteRepository();
    final container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(notesProvider.future);
    expect(container.read(notesProvider).valueOrNull, isEmpty);

    await container
        .read(notesProvider.notifier)
        .save(title: '', content: 'Bonjour le monde');

    final allNotes = container.read(filteredNotesProvider).valueOrNull;
    expect(allNotes, hasLength(1));
    expect(allNotes!.single.title, 'Bonjour');

    container.read(notesQueryProvider.notifier).state = 'monde';
    expect(
      container.read(filteredNotesProvider).valueOrNull,
      hasLength(1),
    );

    container.read(notesQueryProvider.notifier).state = 'absent';
    expect(container.read(filteredNotesProvider).valueOrNull, isEmpty);
  });

  test('NotesNotifier propage les erreurs de validation', () async {
    final repository = FakeNoteRepository();
    final container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(notesProvider.future);

    await expectLater(
      container
          .read(notesProvider.notifier)
          .save(title: ' ', content: ' '),
      throwsA(isA<NoteValidationException>()),
    );
    expect(container.read(notesProvider).valueOrNull, isEmpty);
    expect(repository.notes, isEmpty);
  });
}
