import '../entities/folder_entity.dart';
import '../repositories/folder_repository.dart';

class SaveFolderUseCase {
  final FolderRepository _repository;

  SaveFolderUseCase(this._repository);

  Future<void> call(FolderEntity folder) async {
    return _repository.saveFolder(folder);
  }
}
