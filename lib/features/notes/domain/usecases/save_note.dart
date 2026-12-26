import '../entities/note.dart';
import '../note_validation_exception.dart';
import '../repositories/note_repository.dart';

/// Valide puis enregistre une note.
///
/// Règles métier :
/// - une note doit avoir un titre ou un contenu ;
/// - si le titre est vide, le premier mot du contenu sert de titre ;
/// - une note peut avoir un titre sans contenu ;
/// - la date de création d'origine est conservée lors d'une modification.
class SaveNote {
  const SaveNote(this._repository);

  final NoteRepository _repository;

  Future<Note> call({
    Note? existing,
    required String title,
    required String content,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedContent = content.trim();

    if (trimmedTitle.isEmpty && trimmedContent.isEmpty) {
      throw const NoteValidationException(
        'Ajoutez un titre ou un contenu pour enregistrer la note.',
      );
    }

    var finalTitle = trimmedTitle;
    if (finalTitle.isEmpty) {
      final firstWord = trimmedContent.split(RegExp(r'\s+')).first;
      finalTitle = firstWord.length > 40
          ? firstWord.substring(0, 40)
          : firstWord;
    }

    final note = Note(
      id: existing?.id,
      title: finalTitle,
      content: trimmedContent,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    return _repository.saveNote(note);
  }
}
