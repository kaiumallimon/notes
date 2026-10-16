import '../repositories/folder_repository.dart';

class DeleteFolderUseCase {
  final FolderRepository _repository;

  DeleteFolderUseCase(this._repository);

  Future<void> call(String id) async {
    return _repository.deleteFolder(id);
  }
}
