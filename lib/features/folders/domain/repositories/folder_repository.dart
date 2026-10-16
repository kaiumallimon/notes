import '../entities/folder_entity.dart';

abstract class FolderRepository {
  Future<List<FolderEntity>> getFolders();
  Future<FolderEntity?> getFolderById(String id);
  Future<void> saveFolder(FolderEntity folder);
  Future<void> deleteFolder(String id);
  Future<void> clearAll();
}
