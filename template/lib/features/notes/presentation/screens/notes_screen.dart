import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/enum/the_states.dart';
import 'package:getx_mvp_template/core/routes/app_routes.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/app_error_view.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/app_loading_view.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/no_record_found.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_controller.dart';
import 'package:getx_mvp_template/features/notes/presentation/widgets/note_tile_widget.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotesController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add',
        onPressed: () => Get.toNamed<void>(AppRoutes.noteForm),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        final state = controller.state.value;
        if (state == TheStates.initial || state == TheStates.loading) {
          return const AppLoadingView();
        }
        if (state == TheStates.error && controller.records.isEmpty) {
          return AppErrorView(
            message: controller.errorMessage.value,
            onRetry: controller.fetchNotes,
          );
        }
        if (controller.records.isEmpty) return const NoRecordFound();
        final showFooter = state == TheStates.loadingMore;
        return RefreshIndicator(
          onRefresh: controller.fetchNotes,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              final metrics = notification.metrics;
              if (metrics.pixels >= metrics.maxScrollExtent - 200) {
                controller.loadMore();
              }
              return false;
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: controller.records.length + (showFooter ? 1 : 0),
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                if (index >= controller.records.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final record = controller.records[index];
                return NoteTileWidget(
                  record: record,
                  onTap: () => Get.toNamed<void>(
                    AppRoutes.noteDetail,
                    arguments: record,
                  ),
                );
              },
            ),
          ),
        );
      }),
    );
  }
}
