import 'package:get/get.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';
import 'package:getx_mvp_template/features/notes/data/repository/notes_repository.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/note_form_controller.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_bindings.dart';

/// Opens the form empty, or for editing when the route argument is a record.
class NoteFormBindings extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<NotesRepository>()) {
      NotesBindings().dependencies();
    }
    final argument = Get.arguments;
    Get.put(
      NoteFormController(
        Get.find<NotesRepository>(),
        editing: argument is NoteModel ? argument : null,
      ),
    );
  }
}
