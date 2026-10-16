import '../entities/folder_entity.dart';
import '../repositories/folder_repository.dart';

class GetFoldersUseCase {
  final FolderRepository _repository;

  GetFoldersUseCase(this._repository);

  Future<List<FolderEntity>> call() async {
    return _repository.getFolders();
  }
}
