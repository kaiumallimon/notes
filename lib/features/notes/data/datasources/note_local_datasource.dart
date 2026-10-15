import 'package:hive/hive.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/strings/app_strings.dart';
import '../models/note_model.dart';

abstract class NoteLocalDataSource {
  Future<List<NoteModel>> getNotes();
  Future<NoteModel?> getNoteById(String id);
  Future<void> saveNote(NoteModel note);
  Future<void> deleteNote(String id);
  Future<void> clearAll();
}

class NoteLocalDataSourceImpl implements NoteLocalDataSource {
  final Box<NoteModel> _box;

  NoteLocalDataSourceImpl(this._box);

  static Future<Box<NoteModel>> openBox() async {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(NoteModelAdapter());
    }
    return Hive.openBox<NoteModel>(AppKeys.notesBoxName);
  }

  @override
  Future<List<NoteModel>> getNotes() async {
    try {
      return _box.values.toList();
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<NoteModel?> getNoteById(String id) async {
    try {
      return _box.get(id);
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<void> saveNote(NoteModel note) async {
    try {
      await _box.put(note.id, note);
    } catch (e) {
      throw DatabaseException('${AppStrings.errorDatabase}: $e');
    }
  }

  @override
  Future<void> deleteNote(String id) async {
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
