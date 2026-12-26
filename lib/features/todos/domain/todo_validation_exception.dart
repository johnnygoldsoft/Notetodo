/// Erreur de validation fonctionnelle d'une tâche.
class TodoValidationException implements Exception {
  const TodoValidationException(this.message);

  final String message;

  @override
  String toString() => 'TodoValidationException: $message';
}
