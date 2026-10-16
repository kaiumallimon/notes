import 'package:flutter/foundation.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/save_task_usecase.dart';
import '../../domain/usecases/toggle_task_done_usecase.dart';

class TasksProvider extends ChangeNotifier {
  final GetTasksUseCase _getTasksUseCase;
  final SaveTaskUseCase _saveTaskUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;
  final ToggleTaskDoneUseCase _toggleTaskDoneUseCase;

  List<TaskEntity> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  TasksProvider(
    this._getTasksUseCase,
    this._saveTaskUseCase,
    this._deleteTaskUseCase,
    this._toggleTaskDoneUseCase,
  ) {
    loadTasks();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Upcoming (undone) tasks sorted in descending order by creation date (newest first)
  List<TaskEntity> get upcomingTasks {
    final upcoming = _tasks.where((t) => !t.isDone).toList();
    upcoming.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return upcoming;
  }

  /// Done tasks moved to the bottom, sorted in descending order by completion/creation date
  List<TaskEntity> get doneTasks {
    final done = _tasks.where((t) => t.isDone).toList();
    done.sort((a, b) {
      final aDate = a.completedAt ?? a.createdAt;
      final bDate = b.completedAt ?? b.createdAt;
      return bDate.compareTo(aDate);
    });
    return done;
  }

  /// Combined list with upcoming tasks at the top and done tasks at the bottom
  List<TaskEntity> get allTasksSorted {
    return [...upcomingTasks, ...doneTasks];
  }

  bool get hasTasks => _tasks.isNotEmpty;
  int get upcomingCount => upcomingTasks.length;
  int get doneCount => doneTasks.length;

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

  Future<void> addTask(String title, {String description = '', DateTime? dueDate}) async {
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
      await _toggleTaskDoneUseCase(id);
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
}
