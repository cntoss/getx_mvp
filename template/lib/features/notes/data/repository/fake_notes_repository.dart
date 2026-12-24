import 'package:dartz/dartz.dart';
import 'package:getx_mvp_template/core/network/errors/app_error.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';
import 'package:getx_mvp_template/features/notes/data/repository/notes_repository.dart';

/// In-memory data for building screens before the backend exists.
class FakeNotesRepository implements NotesRepository {
  FakeNotesRepository({
    this.delay = const Duration(milliseconds: 500),
    int seedCount = 45,
  }) : _records = List<NoteModel>.generate(seedCount, (index) {
         final number = index + 1;
         return NoteModel(
           id: '$number',
           title: 'Note $number',
           description: 'Sample description $number',
         );
       }),
       _nextId = seedCount + 1;

  final Duration delay;
  final List<NoteModel> _records;
  int _nextId;

  @override
  Future<Either<AppError, List<NoteModel>>> fetchNotes({
    required int page,
  }) async {
    await Future<void>.delayed(delay);
    final start = (page - 1) * NotesRepository.pageSize;
    if (start >= _records.length) return const Right([]);
    return Right(_records.skip(start).take(NotesRepository.pageSize).toList());
  }

  @override
  Future<Either<AppError, NoteModel>> saveNote(NoteModel record) async {
    await Future<void>.delayed(delay);
    if (record.id.isEmpty) {
      final created = record.copyWith(id: '$_nextId');
      _nextId++;
      _records.insert(0, created);
      return Right(created);
    }
    final index = _records.indexWhere((item) => item.id == record.id);
    if (index == -1) {
      return const Left(ApiErrorResponse('Record not found', statusCode: 404));
    }
    _records[index] = record;
    return Right(record);
  }

  @override
  Future<Either<AppError, Unit>> deleteNote(String id) async {
    await Future<void>.delayed(delay);
    _records.removeWhere((item) => item.id == id);
    return const Right(unit);
  }
}
