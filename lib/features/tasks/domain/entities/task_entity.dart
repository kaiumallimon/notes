import 'package:flutter/foundation.dart';

/// Pure domain entity representing a subtask item within a task.
@immutable
class SubTaskEntity {
  final String id;
  final String title;
  final bool isDone;

  const SubTaskEntity({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  SubTaskEntity copyWith({
    String? id,
    String? title,
    bool? isDone,
  }) {
    return SubTaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };

  factory SubTaskEntity.fromMap(Map<dynamic, dynamic> map) => SubTaskEntity(
        id: map['id'] as String? ?? '',
        title: map['title'] as String? ?? '',
        isDone: map['isDone'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubTaskEntity &&
        other.id == id &&
        other.title == title &&
        other.isDone == isDone;
  }

  @override
  int get hashCode => Object.hash(id, title, isDone);

  @override
  String toString() => 'SubTaskEntity(id: $id, title: $title, isDone: $isDone)';
}

/// Pure domain entity representing a task item.
@immutable
class TaskEntity {
  final String id;
  final String title;
  final String description;
  final bool isDone;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? dueDate;
  final List<SubTaskEntity> subtasks;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
    this.isArchived = false,
    required this.createdAt,
    this.completedAt,
    this.dueDate,
    this.subtasks = const [],
  });

  bool get isEmpty => title.trim().isEmpty;

  int get completedSubtasksCount => subtasks.where((s) => s.isDone).length;
  int get totalSubtasksCount => subtasks.length;
  bool get hasSubtasks => subtasks.isNotEmpty;
  bool get isAllSubtasksDone => hasSubtasks && completedSubtasksCount == totalSubtasksCount;

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    bool? isDone,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? dueDate,
    List<SubTaskEntity>? subtasks,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      dueDate: dueDate ?? this.dueDate,
      subtasks: subtasks ?? this.subtasks,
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
        other.isArchived == isArchived &&
        other.createdAt == createdAt &&
        other.completedAt == completedAt &&
        other.dueDate == dueDate &&
        listEquals(other.subtasks, subtasks);
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      description,
      isDone,
      isArchived,
      createdAt,
      completedAt,
      dueDate,
      Object.hashAll(subtasks),
    );
  }

  @override
  String toString() {
    return 'TaskEntity(id: $id, title: $title, isDone: $isDone, isArchived: $isArchived, createdAt: $createdAt, subtasks: ${subtasks.length})';
  }
}
