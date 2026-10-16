import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class SaveTaskUseCase {
  final TaskRepository _repository;

  SaveTaskUseCase(this._repository);

  Future<void> call(TaskEntity task) async {
    return _repository.saveTask(task);
  }
}
