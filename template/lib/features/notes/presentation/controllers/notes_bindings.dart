import 'package:get/get.dart';
import 'package:getx_mvp_template/core/config/app_config.dart';
import 'package:getx_mvp_template/core/network/dio_api_client.dart';
import 'package:getx_mvp_template/features/notes/data/repository/api_notes_repository.dart';
import 'package:getx_mvp_template/features/notes/data/repository/fake_notes_repository.dart';
import 'package:getx_mvp_template/features/notes/data/repository/notes_repository.dart';
import 'package:getx_mvp_template/features/notes/data/source/notes_remote_source.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_controller.dart';

/// Remote source, then repository, then controller.
class NotesBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotesRemoteSource>(
      () => NotesRemoteSource(Get.find<DioApiClient>()),
      fenix: true,
    );
    Get.lazyPut<NotesRepository>(
      () => AppConfig.useFakeData
          ? FakeNotesRepository()
          : ApiNotesRepository(Get.find<NotesRemoteSource>()),
      fenix: true,
    );
    Get.lazyPut<NotesController>(
      () => NotesController(Get.find<NotesRepository>()),
      fenix: true,
    );
  }
}
