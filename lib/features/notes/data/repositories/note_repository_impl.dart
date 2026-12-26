import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_local_data_source.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  const NoteRepositoryImpl(this._localDataSource);

  final NoteLocalDataSource _localDataSource;

  @override
  Future<List<Note>> getNotes() async {
    final models = await _localDataSource.fetchNotes();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<Note> saveNote(Note note) async {
    final model = NoteModel.fromEntity(note);
    final saved = note.id == null
        ? await _localDataSource.insertNote(model)
        : await _localDataSource.updateNote(model);
    return saved.toEntity();
  }

  @override
  Future<void> deleteNote(int id) => _localDataSource.deleteNote(id);
}
