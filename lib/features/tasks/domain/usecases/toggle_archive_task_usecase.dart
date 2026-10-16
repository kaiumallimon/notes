import '../repositories/task_repository.dart';

class ToggleArchiveTaskUseCase {
  final TaskRepository _repository;

  ToggleArchiveTaskUseCase(this._repository);

  Future<void> call(String id) async {
    return _repository.toggleArchiveTask(id);
  }
}
