import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/enum/the_states.dart';
import 'package:getx_mvp_template/core/utils/dialog_helper.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';
import 'package:getx_mvp_template/features/notes/data/repository/notes_repository.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_controller.dart';

/// Create and edit form. Pass [editing] to edit an existing record.
class NoteFormController extends GetxController {
  NoteFormController(this._repository, {this.editing});

  final NotesRepository _repository;
  final NoteModel? editing;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final Rx<TheStates> state = TheStates.initial.obs;

  bool get isEditing => editing != null;

  @override
  void onInit() {
    super.onInit();
    titleController.text = editing?.title ?? '';
    descriptionController.text = editing?.description ?? '';
  }

  /// Validates the form, then saves.
  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final saved = await save(
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
    );
    if (saved) Get.back<void>();
  }

  /// Returns true when the record was saved.
  Future<bool> save({required String title, String description = ''}) async {
    state.value = TheStates.loading;
    final draft = (editing ?? const NoteModel(id: '', title: '')).copyWith(
      title: title,
      description: description,
    );
    final result = await _repository.saveNote(draft);
    return result.fold(
      (error) {
        state.value = TheStates.error;
        DialogHelper.showSnackBar(error.message);
        return false;
      },
      (saved) {
        state.value = TheStates.success;
        if (Get.isRegistered<NotesController>()) {
          Get.find<NotesController>().applySaved(saved);
        }
        return true;
      },
    );
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
