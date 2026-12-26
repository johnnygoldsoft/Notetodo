import '../../domain/entities/todo.dart';

/// Représentation SQLite d'une tâche.
class TodoModel {
  const TodoModel({
    this.id,
    required this.title,
    required this.description,
    this.reminder,
    required this.completed,
    this.notificationId,
  });

  factory TodoModel.fromMap(Map<String, Object?> map) {
    final reminderValue = map['reminder'] as String?;
    return TodoModel(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      reminder: reminderValue == null ? null : DateTime.parse(reminderValue),
      completed: ((map['completed'] as int?) ?? 0) == 1,
      notificationId: map['notification_id'] as int?,
    );
  }

  factory TodoModel.fromEntity(Todo todo) {
    return TodoModel(
      id: todo.id,
      title: todo.title,
      description: todo.description,
      reminder: todo.reminder,
      completed: todo.completed,
      notificationId: todo.notificationId,
    );
  }

  final int? id;
  final String title;
  final String description;
  final DateTime? reminder;
  final bool completed;
  final int? notificationId;

  TodoModel copyWith({int? id}) {
    return TodoModel(
      id: id ?? this.id,
      title: title,
      description: description,
      reminder: reminder,
      completed: completed,
      notificationId: notificationId,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'reminder': reminder?.toIso8601String(),
      'completed': completed ? 1 : 0,
      'notification_id': notificationId,
    };
  }

  Todo toEntity() {
    return Todo(
      id: id,
      title: title,
      description: description,
      reminder: reminder,
      completed: completed,
      notificationId: notificationId,
    );
  }
}
