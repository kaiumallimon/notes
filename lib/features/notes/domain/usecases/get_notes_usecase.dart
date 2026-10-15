import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class GetNotesUseCase {
  final NoteRepository _repository;
  const GetNotesUseCase(this._repository);

  Future<List<NoteEntity>> call() => _repository.getAllNotes();
}
