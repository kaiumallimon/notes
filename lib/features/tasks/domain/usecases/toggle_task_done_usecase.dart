import '../repositories/task_repository.dart';

class ToggleTaskDoneUseCase {
  final TaskRepository _repository;

  ToggleTaskDoneUseCase(this._repository);

  Future<void> call(String id) async {
    return _repository.toggleTaskDone(id);
  }
}
