/// Entité métier représentant une tâche.
class Todo {
  const Todo({
    this.id,
    required this.title,
    this.description = '',
    this.reminder,
    this.completed = false,
    this.notificationId,
  });

  static const Object _unset = Object();

  final int? id;
  final String title;
  final String description;
  final DateTime? reminder;
  final bool completed;
  final int? notificationId;

  Todo copyWith({
    int? id,
    String? title,
    String? description,
    Object? reminder = _unset,
    bool? completed,
    Object? notificationId = _unset,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      reminder: identical(reminder, _unset)
          ? this.reminder
          : reminder as DateTime?,
      completed: completed ?? this.completed,
      notificationId: identical(notificationId, _unset)
          ? this.notificationId
          : notificationId as int?,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Todo &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.reminder == reminder &&
        other.completed == completed &&
        other.notificationId == notificationId;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, description, reminder, completed, notificationId);
}
