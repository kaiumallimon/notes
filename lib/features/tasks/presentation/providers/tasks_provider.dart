import 'package:flutter/foundation.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/save_task_usecase.dart';
import '../../domain/usecases/toggle_archive_task_usecase.dart';
import '../../domain/usecases/toggle_task_done_usecase.dart';

class TasksProvider extends ChangeNotifier {
  final GetTasksUseCase _getTasksUseCase;
  final SaveTaskUseCase _saveTaskUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;
  final ToggleTaskDoneUseCase _toggleTaskDoneUseCase;
  final ToggleArchiveTaskUseCase? _toggleArchiveTaskUseCase;

  List<TaskEntity> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  TasksProvider(
    this._getTasksUseCase,
    this._saveTaskUseCase,
    this._deleteTaskUseCase,
    this._toggleTaskDoneUseCase, [
    this._toggleArchiveTaskUseCase,
  ]) {
    loadTasks();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Upcoming (undone, unarchived) tasks sorted in descending order by creation date (newest first)
  List<TaskEntity> get upcomingTasks {
    final upcoming = _tasks.where((t) => !t.isDone && !t.isArchived).toList();
    upcoming.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return upcoming;
  }

  /// Done (completed, unarchived) tasks moved to the bottom, sorted in descending order by completion/creation date
  List<TaskEntity> get doneTasks {
    final done = _tasks.where((t) => t.isDone && !t.isArchived).toList();
    done.sort((a, b) {
      final aDate = a.completedAt ?? a.createdAt;
      final bDate = b.completedAt ?? b.createdAt;
      return bDate.compareTo(aDate);
    });
    return done;
  }

  /// Archived tasks sorted in descending order by creation date
  List<TaskEntity> get archivedTasks {
    final archived = _tasks.where((t) => t.isArchived).toList();
    archived.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return archived;
  }

  /// Combined list with upcoming tasks at the top and done tasks at the bottom
  List<TaskEntity> get allTasksSorted {
    return [...upcomingTasks, ...doneTasks];
  }

  bool get hasTasks => upcomingTasks.isNotEmpty || doneTasks.isNotEmpty;
  bool get hasArchivedTasks => archivedTasks.isNotEmpty;
  int get upcomingCount => upcomingTasks.length;
  int get doneCount => doneTasks.length;
  int get archivedCount => archivedTasks.length;

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _getTasksUseCase();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(
    String title, {
    String description = '',
    DateTime? dueDate,
    List<SubTaskEntity> subtasks = const [],
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now();
    final task = TaskEntity(
      id: 'task_${now.millisecondsSinceEpoch}',
      title: trimmed,
      description: description.trim(),
      isDone: false,
      createdAt: now,
      dueDate: dueDate,
      subtasks: subtasks,
    );

    try {
      await _saveTaskUseCase(task);
      await loadTasks();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTask(TaskEntity task) async {
    try {
      await _saveTaskUseCase(task);
      await loadTasks();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleTaskDone(String id) async {
    try {
      final task = _tasks.firstWhere((t) => t.id == id);
      if (!task.hasSubtasks) {
        await _toggleTaskDoneUseCase(id);
      } else {
        final newDone = !task.isDone;
        final updatedSubtasks = task.subtasks.map((s) => s.copyWith(isDone: newDone)).toList();
        final updated = task.copyWith(
          isDone: newDone,
          completedAt: newDone ? DateTime.now() : null,
          subtasks: updatedSubtasks,
        );
        await _saveTaskUseCase(updated);
      }
      await loadTasks();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleSubTaskDone(String taskId, String subTaskId) async {
    try {
      final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
      if (taskIndex < 0) return;
      final task = _tasks[taskIndex];

      final updatedSubtasks = task.subtasks.map((s) {
        if (s.id == subTaskId) {
          return s.copyWith(isDone: !s.isDone);
        }
        return s;
      }).toList();

      final allDone = updatedSubtasks.isNotEmpty && updatedSubtasks.every((s) => s.isDone);
      final updated = task.copyWith(
        subtasks: updatedSubtasks,
        isDone: allDone,
        completedAt: allDone ? (task.completedAt ?? DateTime.now()) : null,
      );

      await _saveTaskUseCase(updated);
      await loadTasks();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _deleteTaskUseCase(id);
      await loadTasks();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleArchiveTask(String id) async {
    try {
      final toggleArchive = _toggleArchiveTaskUseCase;
      if (toggleArchive != null) {
        await toggleArchive(id);
      } else {
        final task = _tasks.firstWhere((t) => t.id == id);
        await _saveTaskUseCase(task.copyWith(isArchived: !task.isArchived));
      }
      await loadTasks();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
