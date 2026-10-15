import 'package:flutter/foundation.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/usecases/delete_note_usecase.dart';
import '../../domain/usecases/get_notes_usecase.dart';
import '../../domain/usecases/save_note_usecase.dart';
import '../../domain/usecases/toggle_archive_usecase.dart';
import '../../domain/usecases/toggle_pin_usecase.dart';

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

  /// Active notes that are NOT archived
  List<NoteEntity> get activeNotes {
    final active = _allNotes.where((n) => !n.isArchived).toList();
    if (_selectedTag == null) return active;
    return active.where((n) => n.tags.contains(_selectedTag)).toList();
  }

  /// Pinned active notes
  List<NoteEntity> get pinnedNotes => activeNotes.where((n) => n.isPinned).toList();

  /// Unpinned active notes
  List<NoteEntity> get otherNotes => activeNotes.where((n) => !n.isPinned).toList();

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
