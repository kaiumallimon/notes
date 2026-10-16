import 'package:flutter/foundation.dart';

/// Pure domain entity representing a task item.
@immutable
class TaskEntity {
  final String id;
  final String title;
  final String description;
  final bool isDone;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? dueDate;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
    required this.createdAt,
    this.completedAt,
    this.dueDate,
  });

  bool get isEmpty => title.trim().isEmpty;

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    bool? isDone,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? dueDate,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskEntity &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.isDone == isDone &&
        other.createdAt == createdAt &&
        other.completedAt == completedAt &&
        other.dueDate == dueDate;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      description,
      isDone,
      createdAt,
      completedAt,
      dueDate,
    );
  }

  @override
  String toString() {
    return 'TaskEntity(id: $id, title: $title, isDone: $isDone, createdAt: $createdAt)';
  }
}
