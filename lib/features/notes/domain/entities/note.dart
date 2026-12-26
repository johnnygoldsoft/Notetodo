/// Entité métier représentant une note.
class Note {
  const Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final String content;
  final DateTime createdAt;

  Note copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Note &&
        other.id == id &&
        other.title == title &&
        other.content == content &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(id, title, content, createdAt);
}
