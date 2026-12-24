import 'package:get/get.dart';
import 'package:getx_mvp_template/core/enum/the_states.dart';
import 'package:getx_mvp_template/core/utils/dialog_helper.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';
import 'package:getx_mvp_template/features/notes/data/repository/notes_repository.dart';

/// List state: first load, refresh, pagination and delete.
class NotesController extends GetxController {
  NotesController(this._repository);

  final NotesRepository _repository;

  final RxList<NoteModel> records = <NoteModel>[].obs;
  final Rx<TheStates> state = TheStates.initial.obs;
  final RxString errorMessage = ''.obs;

  int _page = 1;
  bool _hasMore = true;

  bool get hasMore => _hasMore;

  @override
  void onInit() {
    super.onInit();
    fetchNotes();
  }

  /// Loads the first page. Also used for pull-to-refresh and retry.
  Future<void> fetchNotes() async {
    if (records.isEmpty) state.value = TheStates.loading;
    final result = await _repository.fetchNotes(page: 1);
    result.fold(
      (error) {
        errorMessage.value = error.message;
        state.value = TheStates.error;
      },
      (page) {
        _page = 1;
        _hasMore = page.length >= NotesRepository.pageSize;
        records.assignAll(page);
        state.value = TheStates.success;
      },
    );
  }

  /// Loads the next page when the list is scrolled near its end.
  Future<void> loadMore() async {
    if (!_hasMore || state.value != TheStates.success) return;
    state.value = TheStates.loadingMore;
    final result = await _repository.fetchNotes(page: _page + 1);
    result.fold((error) => DialogHelper.showSnackBar(error.message), (page) {
      _page++;
      _hasMore = page.length >= NotesRepository.pageSize;
      records.addAll(page);
    });
    state.value = TheStates.success;
  }

  /// Returns true when the record was deleted.
  Future<bool> deleteNote(NoteModel record) async {
    final result = await _repository.deleteNote(record.id);
    return result.fold(
      (error) {
        DialogHelper.showSnackBar(error.message);
        return false;
      },
      (_) {
        records.removeWhere((item) => item.id == record.id);
        return true;
      },
    );
  }

  /// Puts a created or updated record into the list without a refetch.
  void applySaved(NoteModel record) {
    final index = records.indexWhere((item) => item.id == record.id);
    if (index == -1) {
      records.insert(0, record);
    } else {
      records[index] = record;
    }
  }
}
