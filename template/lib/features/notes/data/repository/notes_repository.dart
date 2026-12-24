import 'package:dartz/dartz.dart';
import 'package:getx_mvp_template/core/network/errors/app_error.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';

/// Contract the controllers depend on. [ApiNotesRepository] talks to the
/// backend; [FakeNotesRepository] works with no backend at all.
abstract class NotesRepository {
  static const int pageSize = 20;

  /// Returns one page, starting at page 1.
  Future<Either<AppError, List<NoteModel>>> fetchNotes({required int page});

  /// Creates the record when its id is empty, updates it otherwise.
  Future<Either<AppError, NoteModel>> saveNote(NoteModel record);

  Future<Either<AppError, Unit>> deleteNote(String id);
}
