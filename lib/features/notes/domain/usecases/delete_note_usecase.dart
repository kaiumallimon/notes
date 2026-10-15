import '../repositories/note_repository.dart';

class DeleteNoteUseCase {
  final NoteRepository _repository;
  const DeleteNoteUseCase(this._repository);

  Future<void> call(String id) => _repository.deleteNote(id);
}
