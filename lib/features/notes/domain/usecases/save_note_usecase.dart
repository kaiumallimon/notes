import '../../../../core/error/failures.dart';
import '../../../../core/strings/app_strings.dart';
import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class SaveNoteUseCase {
  final NoteRepository _repository;
  const SaveNoteUseCase(this._repository);

  Future<void> call(NoteEntity note) async {
    if (note.isEmpty) {
      throw const ValidationFailure(AppStrings.errorEmptyNote);
    }
    await _repository.saveNote(note);
  }
}
