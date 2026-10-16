import '../../domain/entities/folder_entity.dart';
import '../../domain/repositories/folder_repository.dart';
import '../datasources/folder_local_datasource.dart';
import '../models/folder_model.dart';

class FolderRepositoryImpl implements FolderRepository {
  final FolderLocalDataSource _dataSource;

  FolderRepositoryImpl(this._dataSource);

  @override
  Future<List<FolderEntity>> getFolders() async {
    final models = await _dataSource.getFolders();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<FolderEntity?> getFolderById(String id) async {
    final model = await _dataSource.getFolderById(id);
    return model?.toEntity();
  }

  @override
  Future<void> saveFolder(FolderEntity folder) async {
    final model = FolderModel.fromEntity(folder);
    await _dataSource.saveFolder(model);
  }

  @override
  Future<void> deleteFolder(String id) async {
    await _dataSource.deleteFolder(id);
  }

  @override
  Future<void> clearAll() async {
    await _dataSource.clearAll();
  }
}
