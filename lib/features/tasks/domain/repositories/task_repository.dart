import '../entities/task_entity.dart';

abstract class TaskRepository {
  Future<List<TaskEntity>> getTasks();
  Future<TaskEntity?> getTaskById(String id);
  Future<void> saveTask(TaskEntity task);
  Future<void> deleteTask(String id);
  Future<void> toggleTaskDone(String id);
  Future<void> toggleArchiveTask(String id);
  Future<void> clearAll();
}
