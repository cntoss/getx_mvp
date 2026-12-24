import 'package:get/get.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';
import 'package:getx_mvp_template/features/splash/presentation/controllers/splash_controller.dart';

class SplashBindings extends Bindings {
  @override
  void dependencies() {
    Get.put(SplashController(Get.find<GlobalController>()));
  }
}
