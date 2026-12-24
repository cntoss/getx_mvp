import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/routes/app_routes.dart';
import 'package:getx_mvp_template/core/utils/dialog_helper.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_controller.dart';

/// Shows the record passed as the route argument.
class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({super.key});

  Future<void> _delete(NoteModel record) async {
    final confirmed = await DialogHelper.showConfirmationDialog(
      title: 'Delete',
      description: 'This cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    );
    if (!confirmed) return;
    final deleted = await Get.find<NotesController>().deleteNote(record);
    if (deleted) Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final record = Get.arguments as NoteModel;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(record.title),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                Get.offNamed<void>(AppRoutes.noteForm, arguments: record),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(record),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(record.title, style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text(record.description, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
