/// Erreur de validation fonctionnelle d'une note.
class NoteValidationException implements Exception {
  const NoteValidationException(this.message);

  final String message;

  @override
  String toString() => 'NoteValidationException: $message';
}
