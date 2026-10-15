/// Domain entity representing a note.
/// Immutable and decoupled from any database or serialization framework.
class NoteEntity {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;
  final bool isArchived;
  final int colorIndex;
  final List<String> tags;

  const NoteEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
    this.isArchived = false,
    this.colorIndex = 0,
    this.tags = const [],
  });

  bool get isEmpty => title.trim().isEmpty && content.trim().isEmpty;
  bool get isNotEmpty => !isEmpty;

  NoteEntity copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPinned,
    bool? isArchived,
    int? colorIndex,
    List<String>? tags,
  }) {
    return NoteEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      colorIndex: colorIndex ?? this.colorIndex,
      tags: tags ?? this.tags,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          content == other.content &&
          isPinned == other.isPinned &&
          isArchived == other.isArchived &&
          colorIndex == other.colorIndex &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(id, title, content, isPinned, isArchived, colorIndex, updatedAt);
}
