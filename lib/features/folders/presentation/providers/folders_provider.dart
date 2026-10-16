import 'package:flutter/foundation.dart';
import '../../domain/entities/folder_entity.dart';
import '../../domain/usecases/delete_folder_usecase.dart';
import '../../domain/usecases/get_folders_usecase.dart';
import '../../domain/usecases/save_folder_usecase.dart';

class FoldersProvider extends ChangeNotifier {
  final GetFoldersUseCase _getFoldersUseCase;
  final SaveFolderUseCase _saveFolderUseCase;
  final DeleteFolderUseCase _deleteFolderUseCase;

  List<FolderEntity> _folders = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedFolderId;

  FoldersProvider(
    this._getFoldersUseCase,
    this._saveFolderUseCase,
    this._deleteFolderUseCase,
  ) {
    loadFolders();
  }

  List<FolderEntity> get folders => List.unmodifiable(_folders);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedFolderId => _selectedFolderId;

  FolderEntity? get selectedFolder {
    if (_selectedFolderId == null) return null;
    try {
      return _folders.firstWhere((f) => f.id == _selectedFolderId);
    } catch (_) {
      return null;
    }
  }

  void selectFolder(String? id) {
    _selectedFolderId = id;
    notifyListeners();
  }

  Future<void> loadFolders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _folders = await _getFoldersUseCase();
      _folders.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addFolder(String name, {int colorIndex = 0}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now();
    final folder = FolderEntity(
      id: 'folder_${now.millisecondsSinceEpoch}',
      name: trimmed,
      colorIndex: colorIndex,
      createdAt: now,
    );

    try {
      await _saveFolderUseCase(folder);
      await loadFolders();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> editFolder(String id, String newName, {int colorIndex = 0}) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final folder = _folders.firstWhere((f) => f.id == id);
    final updated = folder.copyWith(name: trimmed, colorIndex: colorIndex);

    try {
      await _saveFolderUseCase(updated);
      await loadFolders();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteFolder(String id) async {
    try {
      await _deleteFolderUseCase(id);
      if (_selectedFolderId == id) {
        _selectedFolderId = null;
      }
      await loadFolders();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
