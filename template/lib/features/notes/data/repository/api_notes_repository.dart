import 'package:dartz/dartz.dart';
import 'package:getx_mvp_template/core/network/errors/app_error.dart';
import 'package:getx_mvp_template/core/utils/logger.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';
import 'package:getx_mvp_template/features/notes/data/repository/notes_repository.dart';
import 'package:getx_mvp_template/features/notes/data/source/notes_remote_source.dart';

class ApiNotesRepository implements NotesRepository {
  ApiNotesRepository(this._source);

  final NotesRemoteSource _source;

  @override
  Future<Either<AppError, List<NoteModel>>> fetchNotes({required int page}) {
    return _guard(
      () => _source.fetchNotes(page: page, limit: NotesRepository.pageSize),
    );
  }

  @override
  Future<Either<AppError, NoteModel>> saveNote(NoteModel record) {
    return _guard(
      () => record.id.isEmpty
          ? _source.createNote(record)
          : _source.updateNote(record),
    );
  }

  @override
  Future<Either<AppError, Unit>> deleteNote(String id) {
    return _guard(() async {
      await _source.deleteNote(id);
      return unit;
    });
  }

  Future<Either<AppError, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Object catch (error, stackTrace) {
      Logger.error('NotesRepository request failed', error, stackTrace);
      return Left(AppError.from(error));
    }
  }
}
