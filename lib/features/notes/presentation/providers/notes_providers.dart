import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/datasources/note_local_data_source.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_notes.dart';
import '../../domain/usecases/save_note.dart';

final noteLocalDataSourceProvider = Provider<NoteLocalDataSource>((ref) {
  return NoteLocalDataSource(ref.watch(appDatabaseProvider));
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryImpl(ref.watch(noteLocalDataSourceProvider));
});

final getNotesProvider = Provider<GetNotes>((ref) {
  return GetNotes(ref.watch(noteRepositoryProvider));
});

final saveNoteProvider = Provider<SaveNote>((ref) {
  return SaveNote(ref.watch(noteRepositoryProvider));
});

final deleteNoteProvider = Provider<DeleteNote>((ref) {
  return DeleteNote(ref.watch(noteRepositoryProvider));
});

final notesProvider =
    AsyncNotifierProvider<NotesNotifier, List<Note>>(NotesNotifier.new);

class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() => ref.watch(getNotesProvider)();

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(getNotesProvider)());
  }

  Future<Note> save({
    Note? existing,
    required String title,
    required String content,
  }) async {
    final saved = await ref.read(saveNoteProvider)(
      existing: existing,
      title: title,
      content: content,
    );
    await reload();
    return saved;
  }

  Future<void> delete(int id) async {
    await ref.read(deleteNoteProvider)(id);
    await reload();
  }
}

/// Texte saisi dans la barre de recherche.
final notesQueryProvider = StateProvider<String>((ref) => '');

/// Liste filtrée dérivée des notes chargées.
final filteredNotesProvider = Provider<AsyncValue<List<Note>>>((ref) {
  final query = ref.watch(notesQueryProvider).trim().toLowerCase();
  final notesAsync = ref.watch(notesProvider);

  return notesAsync.whenData((notes) {
    if (query.isEmpty) return notes;
    return notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(query) ||
              note.content.toLowerCase().contains(query),
        )
        .toList(growable: false);
  });
});
