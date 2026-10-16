import 'package:hive/hive.dart';
import '../../domain/entities/task_entity.dart';

/// Data model for Hive storage without code generators.
class TaskModel {
  final String id;
  final String title;
  final String description;
  final bool isDone;
  final bool isArchived;
  final int createdAtMillis;
  final int? completedAtMillis;
  final int? dueDateMillis;
  final List<Map<String, dynamic>> subtasks;

  const TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
    this.isArchived = false,
    required this.createdAtMillis,
    this.completedAtMillis,
    this.dueDateMillis,
    this.subtasks = const [],
  });

  /// Map to domain entity
  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      isDone: isDone,
      isArchived: isArchived,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      completedAt: completedAtMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(completedAtMillis!)
          : null,
      dueDate: dueDateMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(dueDateMillis!)
          : null,
      subtasks: subtasks.map(SubTaskEntity.fromMap).toList(),
    );
  }

  /// Factory from domain entity
  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      isDone: entity.isDone,
      isArchived: entity.isArchived,
      createdAtMillis: entity.createdAt.millisecondsSinceEpoch,
      completedAtMillis: entity.completedAt?.millisecondsSinceEpoch,
      dueDateMillis: entity.dueDate?.millisecondsSinceEpoch,
      subtasks: entity.subtasks.map((s) => s.toMap()).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isDone': isDone,
      'isArchived': isArchived,
      'createdAtMillis': createdAtMillis,
      'completedAtMillis': completedAtMillis,
      'dueDateMillis': dueDateMillis,
      'subtasks': subtasks,
    };
  }

  factory TaskModel.fromMap(Map<dynamic, dynamic> map) {
    final rawSubtasks = map['subtasks'];
    final List<Map<String, dynamic>> parsedSubtasks = [];
    if (rawSubtasks is List) {
      for (final item in rawSubtasks) {
        if (item is Map) {
          parsedSubtasks.add(Map<String, dynamic>.from(item));
        }
      }
    }

    return TaskModel(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      isDone: map['isDone'] as bool? ?? false,
      isArchived: map['isArchived'] as bool? ?? false,
      createdAtMillis: map['createdAtMillis'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      completedAtMillis: map['completedAtMillis'] as int?,
      dueDateMillis: map['dueDateMillis'] as int?,
      subtasks: parsedSubtasks,
    );
  }
}

/// Manual Hive TypeAdapter implementation for TaskModel (typeId: 1).
class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 1;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    final rawSubtasks = fields[7];
    final List<Map<String, dynamic>> parsedSubtasks = [];
    if (rawSubtasks is List) {
      for (final item in rawSubtasks) {
        if (item is Map) {
          parsedSubtasks.add(Map<String, dynamic>.from(item));
        }
      }
    }

    return TaskModel(
      id: fields[0] as String? ?? '',
      title: fields[1] as String? ?? '',
      description: fields[2] as String? ?? '',
      isDone: fields[3] as bool? ?? false,
      createdAtMillis: fields[4] as int? ?? 0,
      completedAtMillis: fields[5] as int?,
      dueDateMillis: fields[6] as int?,
      subtasks: parsedSubtasks,
      isArchived: fields[8] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.isDone)
      ..writeByte(4)
      ..write(obj.createdAtMillis)
      ..writeByte(5)
      ..write(obj.completedAtMillis)
      ..writeByte(6)
      ..write(obj.dueDateMillis)
      ..writeByte(7)
      ..write(obj.subtasks)
      ..writeByte(8)
      ..write(obj.isArchived);
  }
}
