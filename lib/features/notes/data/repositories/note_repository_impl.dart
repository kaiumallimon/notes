import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/strings/app_strings.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_local_datasource.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  final NoteLocalDataSource _localDataSource;

  NoteRepositoryImpl(this._localDataSource);

  @override
  Future<List<NoteEntity>> getAllNotes() async {
    try {
      final models = await _localDataSource.getNotes();
      final entities = models.map((m) => m.toEntity()).toList();

      // Sort: pinned first, then by updatedAt descending
      entities.sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return a.isPinned ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });

      return entities;
    } on DatabaseException catch (e) {
      throw DatabaseFailure(e.message);
    } catch (e) {
      throw DatabaseFailure(AppStrings.errorDatabase);
    }
  }

  @override
  Future<NoteEntity?> getNoteById(String id) async {
    try {
      final model = await _localDataSource.getNoteById(id);
      return model?.toEntity();
    } on DatabaseException catch (e) {
      throw DatabaseFailure(e.message);
    } catch (e) {
      throw DatabaseFailure(AppStrings.errorDatabase);
    }
  }

  @override
  Future<void> saveNote(NoteEntity note) async {
    try {
      final model = NoteModel.fromEntity(note);
      await _localDataSource.saveNote(model);
    } on DatabaseException catch (e) {
      throw DatabaseFailure(e.message);
    } catch (e) {
      throw DatabaseFailure(AppStrings.errorDatabase);
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    try {
      await _localDataSource.deleteNote(id);
    } on DatabaseException catch (e) {
      throw DatabaseFailure(e.message);
    } catch (e) {
      throw DatabaseFailure(AppStrings.errorDatabase);
    }
  }

  @override
  Future<void> togglePin(String id) async {
    try {
      final model = await _localDataSource.getNoteById(id);
      if (model == null) {
        throw const NotFoundFailure(AppStrings.errorNoteNotFound);
      }
      final updated = NoteModel(
        id: model.id,
        title: model.title,
        content: model.content,
        createdAtMillis: model.createdAtMillis,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        isPinned: !model.isPinned,
        isArchived: model.isArchived ? false : model.isArchived, // unarchive if pinned
        colorIndex: model.colorIndex,
        tags: model.tags,
      );
      await _localDataSource.saveNote(updated);
    } on DatabaseException catch (e) {
      throw DatabaseFailure(e.message);
    }
  }

  @override
  Future<void> toggleArchive(String id) async {
    try {
      final model = await _localDataSource.getNoteById(id);
      if (model == null) {
        throw const NotFoundFailure(AppStrings.errorNoteNotFound);
      }
      final willArchive = !model.isArchived;
      final updated = NoteModel(
        id: model.id,
        title: model.title,
        content: model.content,
        createdAtMillis: model.createdAtMillis,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        isPinned: willArchive ? false : model.isPinned, // unpin if archived
        isArchived: willArchive,
        colorIndex: model.colorIndex,
        tags: model.tags,
      );
      await _localDataSource.saveNote(updated);
    } on DatabaseException catch (e) {
      throw DatabaseFailure(e.message);
    }
  }

  @override
  Future<List<NoteEntity>> searchNotes(String query) async {
    try {
      final models = await _localDataSource.getNotes();
      final normalized = query.trim().toLowerCase();

      final filtered = models.where((model) {
        final titleMatch = model.title.toLowerCase().contains(normalized);
        final contentMatch = model.content.toLowerCase().contains(normalized);
        final tagMatch = model.tags.any((tag) => tag.toLowerCase().contains(normalized));
        return titleMatch || contentMatch || tagMatch;
      }).map((m) => m.toEntity()).toList();

      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return filtered;
    } on DatabaseException catch (e) {
      throw DatabaseFailure(e.message);
    } catch (e) {
      throw DatabaseFailure(AppStrings.errorDatabase);
    }
  }
}
