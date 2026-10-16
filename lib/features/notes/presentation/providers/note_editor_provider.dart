import 'package:flutter/foundation.dart';
import '../../../../core/utils/id_generator.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/usecases/save_note_usecase.dart';

class NoteEditorProvider extends ChangeNotifier {
  final SaveNoteUseCase _saveNoteUseCase;

  late String _id;
  late String _title;
  late String _content;
  late int _colorIndex;
  late bool _isPinned;
  late bool _isArchived;
  late List<String> _tags;
  String? _folderId;
  late String _alignment;
  late DateTime _createdAt;
  late DateTime _updatedAt;
  bool _isNew = true;
  bool _hasModified = false;

  NoteEditorProvider(this._saveNoteUseCase);

  String get id => _id;
  String get title => _title;
  String get content => _content;
  int get colorIndex => _colorIndex;
  bool get isPinned => _isPinned;
  bool get isArchived => _isArchived;
  List<String> get tags => List.unmodifiable(_tags);
  String? get folderId => _folderId;
  String get alignment => _alignment;
  DateTime get createdAt => _createdAt;
  DateTime get updatedAt => _updatedAt;
  bool get isNew => _isNew;
  bool get hasModified => _hasModified;
  bool get canSave => _title.trim().isNotEmpty || _content.trim().isNotEmpty;

  void init(NoteEntity? initialNote) {
    if (initialNote != null) {
      _id = initialNote.id;
      _title = initialNote.title;
      _content = initialNote.content;
      _colorIndex = initialNote.colorIndex;
      _isPinned = initialNote.isPinned;
      _isArchived = initialNote.isArchived;
      _tags = List.from(initialNote.tags);
      _folderId = initialNote.folderId;
      _alignment = initialNote.alignment;
      _createdAt = initialNote.createdAt;
      _updatedAt = initialNote.updatedAt;
      _isNew = false;
    } else {
      _id = IdGenerator.generateId();
      _title = '';
      _content = '';
      _colorIndex = 0;
      _isPinned = false;
      _isArchived = false;
      _tags = [];
      _folderId = null;
      _alignment = 'left';
      _createdAt = DateTime.now();
      _updatedAt = DateTime.now();
      _isNew = true;
    }
    _hasModified = false;
    notifyListeners();
  }

  void setTitle(String value) {
    if (_title != value) {
      _title = value;
      _hasModified = true;
      notifyListeners();
    }
  }

  void setContent(String value) {
    if (_content != value) {
      _content = value;
      _hasModified = true;
      notifyListeners();
    }
  }

  void setColorIndex(int index) {
    if (_colorIndex != index) {
      _colorIndex = index;
      _hasModified = true;
      notifyListeners();
    }
  }

  void setFolderId(String? id) {
    if (_folderId != id) {
      _folderId = id;
      _hasModified = true;
      notifyListeners();
    }
  }

  void togglePin() {
    _isPinned = !_isPinned;
    if (_isPinned) _isArchived = false;
    _hasModified = true;
    notifyListeners();
  }

  void toggleArchive() {
    _isArchived = !_isArchived;
    if (_isArchived) _isPinned = false;
    _hasModified = true;
    notifyListeners();
  }

  void addTag(String tag) {
    final trimmed = tag.trim();
    if (trimmed.isNotEmpty && !_tags.contains(trimmed)) {
      _tags.add(trimmed);
      _hasModified = true;
      notifyListeners();
    }
  }

  void removeTag(String tag) {
    if (_tags.remove(tag)) {
      _hasModified = true;
      notifyListeners();
    }
  }

  void setAlignment(String value) {
    if (_alignment != value) {
      _alignment = value;
      _hasModified = true;
      notifyListeners();
    }
  }

  NoteEntity toEntity() {
    return NoteEntity(
      id: _id,
      title: _title.trim(),
      content: _content.trim(),
      createdAt: _createdAt,
      updatedAt: DateTime.now(),
      isPinned: _isPinned,
      isArchived: _isArchived,
      colorIndex: _colorIndex,
      tags: _tags,
      folderId: _folderId,
      alignment: _alignment,
    );
  }

  Future<NoteEntity?> save() async {
    if (!canSave) return null;
    final entity = toEntity();
    await _saveNoteUseCase(entity);
    _isNew = false;
    _hasModified = false;
    _updatedAt = entity.updatedAt;
    notifyListeners();
    return entity;
  }
}
