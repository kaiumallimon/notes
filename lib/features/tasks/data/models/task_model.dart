import 'package:hive/hive.dart';
import '../../domain/entities/task_entity.dart';

/// Data model for Hive storage without code generators.
class TaskModel {
  final String id;
  final String title;
  final String description;
  final bool isDone;
  final int createdAtMillis;
  final int? completedAtMillis;
  final int? dueDateMillis;

  const TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
    required this.createdAtMillis,
    this.completedAtMillis,
    this.dueDateMillis,
  });

  /// Map to domain entity
  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      isDone: isDone,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      completedAt: completedAtMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(completedAtMillis!)
          : null,
      dueDate: dueDateMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(dueDateMillis!)
          : null,
    );
  }

  /// Factory from domain entity
  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      isDone: entity.isDone,
      createdAtMillis: entity.createdAt.millisecondsSinceEpoch,
      completedAtMillis: entity.completedAt?.millisecondsSinceEpoch,
      dueDateMillis: entity.dueDate?.millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isDone': isDone,
      'createdAtMillis': createdAtMillis,
      'completedAtMillis': completedAtMillis,
      'dueDateMillis': dueDateMillis,
    };
  }

  factory TaskModel.fromMap(Map<dynamic, dynamic> map) {
    return TaskModel(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      isDone: map['isDone'] as bool? ?? false,
      createdAtMillis: map['createdAtMillis'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      completedAtMillis: map['completedAtMillis'] as int?,
      dueDateMillis: map['dueDateMillis'] as int?,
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
    return TaskModel(
      id: fields[0] as String? ?? '',
      title: fields[1] as String? ?? '',
      description: fields[2] as String? ?? '',
      isDone: fields[3] as bool? ?? false,
      createdAtMillis: fields[4] as int? ?? 0,
      completedAtMillis: fields[5] as int?,
      dueDateMillis: fields[6] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(7)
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
      ..write(obj.dueDateMillis);
  }
}
