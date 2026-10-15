import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class GetNoteByIdUseCase {
  final NoteRepository _repository;
  const GetNoteByIdUseCase(this._repository);

  Future<NoteEntity?> call(String id) => _repository.getNoteById(id);
}
