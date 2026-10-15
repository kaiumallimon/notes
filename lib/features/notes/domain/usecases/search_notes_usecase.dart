import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class SearchNotesUseCase {
  final NoteRepository _repository;
  const SearchNotesUseCase(this._repository);

  Future<List<NoteEntity>> call(String query) => _repository.searchNotes(query);
}
