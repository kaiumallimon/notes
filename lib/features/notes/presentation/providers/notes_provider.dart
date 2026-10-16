import 'package:flutter/foundation.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/usecases/delete_note_usecase.dart';
import '../../domain/usecases/get_notes_usecase.dart';
import '../../domain/usecases/save_note_usecase.dart';
import '../../domain/usecases/toggle_archive_usecase.dart';
import '../../domain/usecases/toggle_pin_usecase.dart';

enum NoteFilterType { all, pinned, recent }

class NotesProvider extends ChangeNotifier {
  final GetNotesUseCase _getNotesUseCase;
  final SaveNoteUseCase _saveNoteUseCase;
  final DeleteNoteUseCase _deleteNoteUseCase;
  final TogglePinUseCase _togglePinUseCase;
  final ToggleArchiveUseCase _toggleArchiveUseCase;

  List<NoteEntity> _allNotes = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedTag;
  String? _selectedFolderId;
  String _searchQuery = '';
  NoteFilterType _filterType = NoteFilterType.all;

  NotesProvider(
    this._getNotesUseCase,
    this._saveNoteUseCase,
    this._deleteNoteUseCase,
    this._togglePinUseCase,
    this._toggleArchiveUseCase,
  ) {
    loadNotes();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedTag => _selectedTag;
  String? get selectedFolderId => _selectedFolderId;
  String get searchQuery => _searchQuery;
  NoteFilterType get filterType => _filterType;

  int get allActiveNotesCount => _allNotes.where((n) => !n.isArchived).length;

  int getNoteCountInFolder(String folderId) {
    return _allNotes.where((n) => !n.isArchived && n.folderId == folderId).length;
  }

  /// Active notes filtered by folder, tag, search query, and filter type
  List<NoteEntity> get activeNotes {
    List<NoteEntity> list = _allNotes.where((n) => !n.isArchived).toList();

    // 1. Folder filter
    if (_selectedFolderId != null) {
      list = list.where((n) => n.folderId == _selectedFolderId).toList();
    }

    // 2. Tag filter
    if (_selectedTag != null) {
      list = list.where((n) => n.tags.contains(_selectedTag)).toList();
    }

    // 3. Search query filter
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((n) {
        final inTitle = n.title.toLowerCase().contains(q);
        final inContent = n.content.toLowerCase().contains(q);
        final inTags = n.tags.any((t) => t.toLowerCase().contains(q));
        return inTitle || inContent || inTags;
      }).toList();
    }

    // 4. Segmented filter type
    switch (_filterType) {
      case NoteFilterType.pinned:
        list = list.where((n) => n.isPinned).toList();
        break;
      case NoteFilterType.recent:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case NoteFilterType.all:
        break;
    }

    return list;
  }

  /// Pinned active notes
  List<NoteEntity> get pinnedNotes {
    if (_filterType == NoteFilterType.recent) return [];
    if (_filterType == NoteFilterType.pinned) return activeNotes;
    return activeNotes.where((n) => n.isPinned).toList();
  }

  /// Unpinned active notes
  List<NoteEntity> get otherNotes {
    if (_filterType == NoteFilterType.recent) return activeNotes;
    if (_filterType == NoteFilterType.pinned) return [];
    return activeNotes.where((n) => !n.isPinned).toList();
  }

  /// Archived notes
  List<NoteEntity> get archivedNotes => _allNotes.where((n) => n.isArchived).toList();

  /// Unique set of tags across all notes
  List<String> get allTags {
    final Set<String> tagSet = {};
    for (final note in _allNotes) {
      tagSet.addAll(note.tags);
    }
    return tagSet.toList()..sort();
  }

  void setSelectedTag(String? tag) {
    if (_selectedTag == tag) {
      _selectedTag = null;
    } else {
      _selectedTag = tag;
    }
    notifyListeners();
  }

  void setSelectedFolder(String? folderId) {
    _selectedFolderId = folderId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterType(NoteFilterType filter) {
    _filterType = filter;
    notifyListeners();
  }

  Future<void> removeFolderFromNotes(String folderId) async {
    final notesInFolder = _allNotes.where((n) => n.folderId == folderId).toList();
    for (final note in notesInFolder) {
      await _saveNoteUseCase(note.copyWith(folderId: null));
    }
    if (_selectedFolderId == folderId) {
      _selectedFolderId = null;
    }
    await loadNotes();
  }

  Future<void> loadNotes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allNotes = await _getNotesUseCase();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveNote(NoteEntity note) async {
    try {
      await _saveNoteUseCase(note);
      await loadNotes();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _deleteNoteUseCase(id);
      await loadNotes();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> togglePin(String id) async {
    try {
      await _togglePinUseCase(id);
      await loadNotes();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleArchive(String id) async {
    try {
      await _toggleArchiveUseCase(id);
      await loadNotes();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
