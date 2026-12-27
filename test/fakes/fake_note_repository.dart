import 'package:note_to_do/features/notes/domain/entities/note.dart';
import 'package:note_to_do/features/notes/domain/repositories/note_repository.dart';

class FakeNoteRepository implements NoteRepository {
  final List<Note> notes = [];
  int _nextId = 1;

  @override
  Future<List<Note>> getNotes() async {
    final sorted = [...notes]
      ..sort((a, b) {
        final byDate = b.createdAt.compareTo(a.createdAt);
        return byDate != 0 ? byDate : (b.id ?? 0).compareTo(a.id ?? 0);
      });
    return sorted;
  }

  @override
  Future<Note> saveNote(Note note) async {
    if (note.id == null) {
      final saved = note.copyWith(id: _nextId++);
      notes.add(saved);
      return saved;
    }
    final index = notes.indexWhere((existing) => existing.id == note.id);
    if (index == -1) {
      throw StateError('Note introuvable');
    }
    notes[index] = note;
    return note;
  }

  @override
  Future<void> deleteNote(int id) async {
    notes.removeWhere((note) => note.id == id);
  }
}
