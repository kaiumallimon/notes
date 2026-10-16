import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource _dataSource;

  TaskRepositoryImpl(this._dataSource);

  @override
  Future<List<TaskEntity>> getTasks() async {
    final models = await _dataSource.getTasks();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<TaskEntity?> getTaskById(String id) async {
    final model = await _dataSource.getTaskById(id);
    return model?.toEntity();
  }

  @override
  Future<void> saveTask(TaskEntity task) async {
    final model = TaskModel.fromEntity(task);
    await _dataSource.saveTask(model);
  }

  @override
  Future<void> deleteTask(String id) async {
    await _dataSource.deleteTask(id);
  }

  @override
  Future<void> toggleTaskDone(String id) async {
    final model = await _dataSource.getTaskById(id);
    if (model != null) {
      final now = DateTime.now();
      final newDone = !model.isDone;
      final updated = TaskModel(
        id: model.id,
        title: model.title,
        description: model.description,
        isDone: newDone,
        isArchived: model.isArchived,
        createdAtMillis: model.createdAtMillis,
        completedAtMillis: newDone ? now.millisecondsSinceEpoch : null,
        dueDateMillis: model.dueDateMillis,
        subtasks: model.subtasks,
      );
      await _dataSource.saveTask(updated);
    }
  }

  @override
  Future<void> toggleArchiveTask(String id) async {
    final model = await _dataSource.getTaskById(id);
    if (model != null) {
      final updated = TaskModel(
        id: model.id,
        title: model.title,
        description: model.description,
        isDone: model.isDone,
        isArchived: !model.isArchived,
        createdAtMillis: model.createdAtMillis,
        completedAtMillis: model.completedAtMillis,
        dueDateMillis: model.dueDateMillis,
        subtasks: model.subtasks,
      );
      await _dataSource.saveTask(updated);
    }
  }

  @override
  Future<void> clearAll() async {
    await _dataSource.clearAll();
  }
}
