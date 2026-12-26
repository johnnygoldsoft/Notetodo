import '../../../../core/database/app_database.dart';
import '../models/note_model.dart';

/// Accès SQLite dédié aux notes.
class NoteLocalDataSource {
  const NoteLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<NoteModel>> fetchNotes() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'notes',
      orderBy: 'createdAt DESC, id DESC',
    );
    return rows.map(NoteModel.fromMap).toList(growable: false);
  }

  Future<NoteModel> insertNote(NoteModel note) async {
    final db = await _appDatabase.database;
    final values = note.toMap()..remove('id');
    final id = await db.insert('notes', values);
    return note.copyWith(id: id);
  }

  Future<NoteModel> updateNote(NoteModel note) async {
    final db = await _appDatabase.database;
    final id = note.id;
    if (id == null) {
      throw ArgumentError('Impossible de modifier une note sans identifiant.');
    }
    final updated = await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated == 0) {
      throw StateError('Note introuvable (id: $id).');
    }
    return note;
  }

  Future<void> deleteNote(int id) async {
    final db = await _appDatabase.database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
