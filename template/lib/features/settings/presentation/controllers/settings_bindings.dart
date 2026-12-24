import 'package:get/get.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';
import 'package:getx_mvp_template/features/settings/presentation/controllers/settings_controller.dart';

class SettingsBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(
      () => SettingsController(Get.find<GlobalController>()),
      fenix: true,
    );
  }
}
