import 'package:hive/hive.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/strings/app_strings.dart';
import '../models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getTasks();
  Future<TaskModel?> getTaskById(String id);
  Future<void> saveTask(TaskModel task);
  Future<void> deleteTask(String id);
  Future<void> clearAll();
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final Box<TaskModel> _box;

  TaskLocalDataSourceImpl(this._box);

  static Future<Box<TaskModel>> openBox() async {
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    return Hive.openBox<TaskModel>(AppKeys.tasksBoxName);
  }

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      return _box.values.toList();
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<TaskModel?> getTaskById(String id) async {
    try {
      return _box.get(id);
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<void> saveTask(TaskModel task) async {
    try {
      await _box.put(task.id, task);
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _box.clear();
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }
}
