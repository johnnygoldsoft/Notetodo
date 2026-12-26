import '../entities/note.dart';

/// Contrat de persistance des notes.
abstract interface class NoteRepository {
  Future<List<Note>> getNotes();

  /// Crée la note si [note.id] est nul, sinon la met à jour.
  Future<Note> saveNote(Note note);

  Future<void> deleteNote(int id);
}
