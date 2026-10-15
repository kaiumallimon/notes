import '../entities/note_entity.dart';

/// Repository interface in the Domain layer defining note operations.
abstract class NoteRepository {
  Future<List<NoteEntity>> getAllNotes();
  Future<NoteEntity?> getNoteById(String id);
  Future<void> saveNote(NoteEntity note);
  Future<void> deleteNote(String id);
  Future<void> togglePin(String id);
  Future<void> toggleArchive(String id);
  Future<List<NoteEntity>> searchNotes(String query);
}
