import 'package:hive/hive.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/strings/app_strings.dart';
import '../models/folder_model.dart';

abstract class FolderLocalDataSource {
  Future<List<FolderModel>> getFolders();
  Future<FolderModel?> getFolderById(String id);
  Future<void> saveFolder(FolderModel folder);
  Future<void> deleteFolder(String id);
  Future<void> clearAll();
}

class FolderLocalDataSourceImpl implements FolderLocalDataSource {
  final Box<FolderModel> _box;

  FolderLocalDataSourceImpl(this._box);

  static Future<Box<FolderModel>> openBox() async {
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(FolderModelAdapter());
    }
    return Hive.openBox<FolderModel>(AppKeys.foldersBoxName);
  }

  @override
  Future<List<FolderModel>> getFolders() async {
    try {
      return _box.values.toList();
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<FolderModel?> getFolderById(String id) async {
    try {
      return _box.get(id);
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<void> saveFolder(FolderModel folder) async {
    try {
      await _box.put(folder.id, folder);
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<void> deleteFolder(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _box.clear();
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }
}
